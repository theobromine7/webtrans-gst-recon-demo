import { Injectable } from '@angular/core';
import {
  BaseBranch,
  SiteBranch,
  ColumnDrilldownSpec,
  ReportDashboardDataConfig,
  DashboardPortletConfig  
} from 'src/app/domain/global/global-domain-models';
import { Router } from '@angular/router';
import { ColDef, ICellRendererParams } from 'ag-grid-community';
import { MatDialog, MatDialogConfig } from '@angular/material/dialog';

let oGbDomainThis: any = null;

@Injectable({
  providedIn: 'root',
})
export class GlobalDomainUtilityService {
  // Store dialog and component references centrally
  public static dialogInstance: MatDialog | null = null;
  public static componentMap: { [key: string]: any } = {};

  public static setDialog(dialog: MatDialog): void {
    GlobalDomainUtilityService.dialogInstance = dialog;
  }

  /**
   * Dynamically registers an array of component classes into the map
   */
  public static registerAllComponents(components: any[]): void {
    components.forEach((comp) => {
      if (comp && comp.name) {
        this.componentMap[comp.name] = comp;
      }
    });
  }

  /**
   * Recursively extracts routes with SideBar=true, componentName, and route from Angular Routes.
   * @param routes Angular Routes array
   * @param routeMap Object to populate with componentName: route
   */
  public static extractRoutesFromRouter(
    routes: any[],
    routeMap: { [key: string]: string },
  ): void {
    routes.forEach((route) => {
      if (route.data?.['componentName'] && route.data?.['route']) {
        routeMap[route.data['componentName']] = route.data['route'];
      }
      // Register dialog component if present
      if (route.data?.['componentName'] && route.component) {
        GlobalDomainUtilityService.componentMap[route.data['componentName']] =
          route.component;
      }
      if (route.children?.length) {
        GlobalDomainUtilityService.extractRoutesFromRouter(
          route.children,
          routeMap,
        );
      }
      const lazyRoutes = (route as any)._loadedConfig?.routes;
      if (lazyRoutes?.length) {
        GlobalDomainUtilityService.extractRoutesFromRouter(
          lazyRoutes,
          routeMap,
        );
      }
    });
  }
  constructor(private dialog: MatDialog) {
    // Set the dialog instance globally if not already set
    if (!GlobalDomainUtilityService.dialogInstance) {
      GlobalDomainUtilityService.dialogInstance = dialog;
    }
  }

  public static doTest(sTestMsg: string): void {
    let aControllingBranches: BaseBranch[] = [];

    if (aControllingBranches.length > 0) {
      console.log(
        'GlobalDomainUtilityService test message ' +
          aControllingBranches[0].Code,
      );
    } else {
      console.log('GlobalDomainUtilityService test message array is empty');
    }
  }
  
  public static getPortletTitleById(sPortletId: string, oReportDashboardDataConfig : ReportDashboardDataConfig): string {
    let sRetValue: string = '';

    oReportDashboardDataConfig.dashboardPortletsConfig.forEach( function(oDashboardPortletConfig: DashboardPortletConfig) {
        if (oDashboardPortletConfig.PortletId === sPortletId) {
          sRetValue = oDashboardPortletConfig.PortletTitle;
        }
    });

    return sRetValue;
  }  

  public static getSiteBranchesForSelectedControllingBranches(
    aSelectedCntrBranches: BaseBranch[],
    aAllSiteBranches: SiteBranch[],
    lFilterLoginUser?: boolean,
  ): BaseBranch[] {
    let aReportingBranchRowIds: string[] = [],
      aRetBranches: SiteBranch[] = [];

    aSelectedCntrBranches.forEach(function (oBaseBranch: BaseBranch) {
      aReportingBranchRowIds.push(oBaseBranch.Code);
    });

    aAllSiteBranches.forEach(function (oSiteBranch: SiteBranch) {
      if (lFilterLoginUser) {
        if (
          aReportingBranchRowIds.indexOf(oSiteBranch.ControllingBranchCode) >
            -1 &&
          oSiteBranch.IsLoginUserAssigned
        ) {
          aRetBranches.push(oSiteBranch);
        }
      } else {
        if (
          aReportingBranchRowIds.indexOf(oSiteBranch.ControllingBranchCode) > -1
        ) {
          aRetBranches.push(oSiteBranch);
        }
      }
    });

    console.log(
      'getSiteBranchesForSelectedControllingBranches() ' +
        aAllSiteBranches.length +
        '  ' +
        aReportingBranchRowIds.length +
        '  ' +
        aRetBranches.length +
        ' ' +
        lFilterLoginUser,
    );

    return aRetBranches;
  }

  public static processAgGridColumnDefinations(
    aColumnDefn: any[],
    sLegacySessionId: string,
    oRouter: Router,
    oGbThis: any = {},
  ): void {
    let aClickableColumns: string[] = [];
    // Ensure dialog reference is set in oGbThis
    if (!oGbThis.dialog && typeof oGbThis.getDialog === 'function') {
      oGbThis.dialog = oGbThis.getDialog();
    }
    aColumnDefn.forEach(function (oColumnDefn: any) {
      if (oColumnDefn.columnDrilldownSpec) {
        if (oColumnDefn.columnDrilldownSpec.navigateType === 'expandable') {
          ((oColumnDefn.cellRenderer = (oAgGridParams: ICellRendererParams) => {
            if (!oAgGridParams.data?.children) return oAgGridParams.value;

            const icon = oAgGridParams.data.expanded ? '-' : '+';

            return `<span style="cursor:pointer;font-weight:600">
                      ${icon} ${oAgGridParams.value}
                    </span>`;
          }),
            (oColumnDefn.onCellClicked = (oAgGridParams: any) => {
              if (!oAgGridParams.data?.children) return;

              oAgGridParams.data.expanded = !oAgGridParams.data.expanded;

              oGbThis.gridApi.setRowData(oGbThis.flattenData());
            }));
        } else {
          oColumnDefn.cellRenderer = (oAgGridParams: ICellRendererParams) => {
            return GlobalDomainUtilityService.getAgGridCellRenderer(
              oAgGridParams,
            );
          };
          oColumnDefn.onCellClicked = (oAgGridParams: any) =>
            GlobalDomainUtilityService.onAgGridClickColumn(
              sLegacySessionId,
              oAgGridParams,
              oColumnDefn.field,
              oColumnDefn.columnDrilldownSpec,
              oRouter,
            );
        }
        aClickableColumns.push(oColumnDefn.field);
      }
    });

    console.log(
      "processAgGridColumnDefinations report has following clickable columns = '{0}'".replace(
        '{0}',
        aClickableColumns.join(),
      ),
    );
  }

  public static getAgGridCellRenderer(oAgGridParms: any): string {
    let nRowIndex: number = oAgGridParms.rowIndex ? oAgGridParms.rowIndex : -1,
      sColumnField: string = oAgGridParms.colDef.field,
      sColumnValue: string = oAgGridParms.data ? oAgGridParms.value : '',
      sRetValue: string =
        '<a style="color: DodgerBlue; cursor: pointer; text-decoration: underline;">{0}</a>'.replace(
          '{0}',
          sColumnValue,
        );

    console.log(
      'getCellRenderer Event: [' +
        Object.keys(oAgGridParms).join() +
        '][' +
        Object.keys(oAgGridParms.colDef).join() +
        ']',
    );
    return sRetValue;
  }

  public static onAgGridClickColumn(
    sLegacySessionId: string,
    oAgGridParm: any,
    sColumnField: string,
    oDrilldownSpec: ColumnDrilldownSpec,
    oRouter: Router,
  ): void {
    let sDebugTmpl: string =
        "onClickColumn Event: [Clicked Field Name = '{0}'][Report Column = '{1}'][Entity Row Id = '{2}'][Field Drilldown Spec = '{3}']",
      sEntityRowId: string = oAgGridParm.data[oDrilldownSpec.entityRowIdField],
      sEntityDocId: string = oAgGridParm.data[oDrilldownSpec.entityDocIdField];

    // Use extractRoutesFromRouter to get the route path for the component (navigateTag)
    let routeMap: { [key: string]: string } = {};
    GlobalDomainUtilityService.extractRoutesFromRouter(
      oRouter.config,
      routeMap,
    );
    let sRoutePath: string =
      routeMap[oDrilldownSpec.navigateTag] || oDrilldownSpec.navigateTag;

    console.log(
      sDebugTmpl
        .replace('{0}', oAgGridParm.colDef.field)
        .replace('{1}', sColumnField)
        .replace('{2}', sEntityRowId)
        .replace('{3}', JSON.stringify(oDrilldownSpec)),
    );

    if (oDrilldownSpec.navigateType === 'dialog') {
      // Open as modal dialog using registered component references
      const dialog = GlobalDomainUtilityService.dialogInstance;
      const component =
        GlobalDomainUtilityService.componentMap[oDrilldownSpec.navigateTag];
      if (component && dialog) {
        const dialogConfig = new MatDialogConfig();
        //dialogConfig.width = '80vw';
        dialogConfig.autoFocus = false;
        dialogConfig.panelClass = 'custom-dialog-container';
        dialogConfig.data = { ID: sEntityRowId };
        dialog.open(component, dialogConfig);
      } else {
        console.error('Dialog or component is undefined:', dialog, component);
      }
    } else {
      const sUrlPath: string = oRouter.serializeUrl(
        oRouter.createUrlTree([sRoutePath], {
          queryParams: {
            LegacySessionId: sLegacySessionId,
            EntityRowId: sEntityRowId,
          },
          queryParamsHandling: null,
        }),
      );
      const basePath = window.location.pathname
        .split('/')
        .slice(0, -1)
        .join('/');
      const fullUrl = window.location.origin + basePath + sUrlPath;
      window.open(fullUrl, '_blank');
    }
  }

  // public static onAgGridClickColumn1(
  //   sLegacySessionId: string,
  //   oAgGridParm: any,
  //   sColumnField: string,
  //   oDrilldownSpec: ColumnDrilldownSpec,
  //   oRouter: Router,
  // ): void {
  //   let sDebugTmpl: string =
  //       "onClickColumn Event: [Clicked Field Name = '{0}'][Report Column = '{1}'][Entity Row Id = '{2}'][Field Drilldown Spec = '{3}']",
  //     sEntityRowId: string = oAgGridParm.data[oDrilldownSpec.entityRowIdField],
  //     sEntityDocId: string = oAgGridParm.data[oDrilldownSpec.entityDocIdField];

  //   // Use extractRoutesFromRouter to get the route path for the component (navigateTag)
  //   let routeMap: { [key: string]: string } = {};
  //   GlobalDomainUtilityService.extractRoutesFromRouter(
  //     oRouter.config,
  //     routeMap,
  //   );
  //   let sRoutePath: string =
  //     routeMap[oDrilldownSpec.navigateTag] || oDrilldownSpec.navigateTag;

  //   console.log(
  //     sDebugTmpl
  //       .replace('{0}', oAgGridParm.colDef.field)
  //       .replace('{1}', sColumnField)
  //       .replace('{2}', sEntityRowId)
  //       .replace('{3}', JSON.stringify(oDrilldownSpec)),
  //   );

  //   const sUrlPath: string = oRouter.serializeUrl(
  //     oRouter.createUrlTree([sRoutePath], {
  //       queryParams: {
  //         LegacySessionId: sLegacySessionId,
  //         EntityRowId: sEntityRowId,
  //       },
  //       queryParamsHandling: null,
  //     }),
  //   );
  //   const basePath = window.location.pathname.split('/').slice(0, -1).join('/');
  //   const fullUrl = window.location.origin + basePath + sUrlPath;
  //   if (oDrilldownSpec.navigateType === 'dialog') {
  //     const width = 800;
  //     const height = 500;

  //     const left = window.screen.width / 2 - width / 2;
  //     const top = window.screen.height / 2 - height / 2;

  //     window.open(
  //       fullUrl,
  //       '_blank',
  //       `width=${width},height=${height},top=${top},left=${left},resizable=yes,scrollbars=yes`,
  //     );
  //   } else {
  //     window.open(fullUrl, '_blank');
  //   }
  // }
}
