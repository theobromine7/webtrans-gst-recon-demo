import { Injectable, inject } from '@angular/core';
import { RestApiService } from 'src/services/api.service';
import { LookupItem, LookupSearch } from 'src/app/shared/lookup-field.component';

const COMBO_COMPONENT_ID = 'SYS_COMBO_DIALOGS';
const COMBO_CONTEXT = 'Get_SearchDataList';
const COMBO_DATA_EXCEPTION = -10;

/**
 * Wraps the SYS_COMBO_DIALOGS / Get_SearchDataList endpoint as a promise so any
 * <app-lookup-field> can be pointed at a combo config id from
 * s_combo_dialog_config with one line:
 *
 *   readonly searchConsignor = this.lookup.fromComboConfig('selectparty_consignor');
 *   <app-lookup-field label="Consignor" [search]="searchConsignor" ... />
 *
 * Replaces the per-page onInputChange() switch blocks that each rebuilt the
 * same SearchSpec payload by hand.
 */
@Injectable({ providedIn: 'root' })
export class LookupService {
  private api = inject(RestApiService);

  /**
   * @param configId    Row id from s_combo_dialog_config, e.g. 'selectparty_consignee'.
   * @param customParms Extra server-side filter values (resolved per call, so a
   *                    dependent field can read the latest parent selection).
   * @param wrapWildcards Most configs expect '%term%'; pass false for the
   *                    configs that match from the start of the string.
   */
  fromComboConfig(
    configId: string,
    customParms: () => Record<string, any> = () => ({}),
    wrapWildcards = true,
  ): LookupSearch {
    return (term: string) => this.search(configId, term, customParms(), wrapWildcards);
  }

  search(
    configId: string,
    term: string,
    customParms: Record<string, any> = {},
    wrapWildcards = true,
  ): Promise<LookupItem[]> {
    const userSearchText = wrapWildcards ? `%${term}%` : term;
    const searchSpec = {
      ConfigId: configId,
      ComboDialogMode: 0,
      UserSearchText: userSearchText,
      UmbrellaSearchText: '%%',
      ExcludeRowIds: '',
      ProcessExcludeRowIds: true,
      CustomSearchParms: customParms,
    };

    return new Promise<LookupItem[]>((resolve, reject) => {
      this.api.getPostApiResponse(
        COMBO_COMPONENT_ID,
        COMBO_CONTEXT,
        { SearchSpec: JSON.stringify(searchSpec) },
        false,
        (response: any) => {
          if (!response || response.Result === COMBO_DATA_EXCEPTION) {
            reject(response?.ErrorMsg || 'Could not load options.');
            return;
          }
          try {
            const payload = JSON.parse(response.DataOutPackets?.[COMBO_CONTEXT] ?? '{}');
            resolve(payload?.SearchDataResult?.resultDataRows ?? []);
          } catch {
            reject('Could not read the search result.');
          }
        },
      );
    });
  }
}
