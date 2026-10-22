import { NumberSymbol } from "@angular/common";

export enum DialogModes {
  WaitDialog = 1,
  InfoDialog = 2,
  ConfirmDialog = 3,
  SearchDataDialog = 4,
  CustomDialog = 5
}

export enum SearchDataMode {
  Combo = 0,
  Dialog = 1,
  SearchBrowse = 2        
}

export interface DataViewColumn {
  title: string,
  data: string
}

export interface SearchDataResult {
  noOfDataRows: number,
  pageSize: number,
  noOfPages: number,
  returnPageNo: number
  resultDataRows: any[]
}

export interface SearchDataSpec {
  ConfigId: string,
  ComboDialogMode: number,
  UserSearchText: string,
  UmbrellaSearchText: string,
  ExcludeRowIds: string,
  ProcessExcludeRowIds: boolean,
  CustomSearchParms: any
}

export interface ComboDialogConfig {
  RowId: number,
  Id: string,
  ComboDialogMode: number,
  IsDualSetup: boolean,
  Version: number,
  Active: boolean,
  Title: string,
  IsComboAndDialog: boolean,  
  CoreElementId: string,
  FilterHandler: any,
  CloseHandler: any,
  ResetValueHandler: any,
  UserSearchText: string,
  UmbrellaSearchText: string,
  SearchParms: any,  
  UserSearchTextMinSize: number,  
  GoToPageNo: 0,
  DataPageSize: number,  
  IsMultiSelect: boolean,  
  DataViewColumns: DataViewColumn[],
  SearchDataMethodType: number,
  CsMethodId: string,
  SqlQuery: string, 
  SearchDataResult: SearchDataResult,
  IsActiveInstance: boolean  
}

export class ComboDialogModelService {
  constructor() {
  }

  public static getDefaultValue(): ComboDialogConfig {
    let oSearchDataResult: SearchDataResult = {
      noOfDataRows: 0,
      pageSize: 0,
      noOfPages: 0,
      returnPageNo: 0,
      resultDataRows: []    
    },oComboDialogConfig: ComboDialogConfig = {
      RowId: 0,
      Id: '',
      ComboDialogMode: 0,
      IsDualSetup: false,
      Version: 0,
      Active: false,
      Title: '',
      IsComboAndDialog: false,  
      CoreElementId: '',
      FilterHandler: {},
      CloseHandler: {},
      ResetValueHandler: {},
      UserSearchText: '',
      UmbrellaSearchText: '',
      UserSearchTextMinSize: 0,  
      GoToPageNo: 0,
      DataPageSize: 0,  
      IsMultiSelect: false,  
      SearchParms: {},
      DataViewColumns: [],
      SearchDataMethodType: 0,
      CsMethodId: '',
      SqlQuery: '', 
      SearchDataResult: oSearchDataResult,
      IsActiveInstance: false      
    }

    return oComboDialogConfig;
  }

  public static mergeClientConfigAndServerConfig(oServerConfig: ComboDialogConfig, oClientConfig: ComboDialogConfig): ComboDialogConfig {
    let oRetConfig: ComboDialogConfig = oServerConfig;

    oRetConfig.CoreElementId = oClientConfig.CoreElementId;
    oRetConfig.ComboDialogMode = oServerConfig.ComboDialogMode; 
    oRetConfig.IsDualSetup = oServerConfig.IsDualSetup; 
    oRetConfig.FilterHandler = oClientConfig.FilterHandler;
    oRetConfig.CloseHandler = oClientConfig.CloseHandler;
    oRetConfig.ResetValueHandler = oClientConfig.ResetValueHandler;    
    oRetConfig.IsComboAndDialog = oClientConfig.IsComboAndDialog;
    oRetConfig.IsActiveInstance = true;

    return oRetConfig;
  }

  public static getCloneConfiguration(oConfig: ComboDialogConfig): ComboDialogConfig {
    let oRetConfig: ComboDialogConfig = ComboDialogModelService.getDefaultValue();

    oRetConfig.Id = oConfig.Id;
    oRetConfig.ComboDialogMode = oConfig.ComboDialogMode;
    oRetConfig.IsDualSetup = oConfig.IsDualSetup;
    oRetConfig.Title = oConfig.Title;
    oRetConfig.IsComboAndDialog = oConfig.IsComboAndDialog;
    oRetConfig.CoreElementId = oConfig.CoreElementId;
    oRetConfig.FilterHandler = oConfig.FilterHandler;
    oRetConfig.CloseHandler = oConfig.CloseHandler;
    oRetConfig.ResetValueHandler = oConfig.ResetValueHandler;
    oRetConfig.UserSearchTextMinSize = oConfig.UserSearchTextMinSize;
    oRetConfig.GoToPageNo = oConfig.GoToPageNo;
    oRetConfig.DataPageSize = oConfig.DataPageSize;
    oRetConfig.IsMultiSelect = oConfig.IsMultiSelect;
    oRetConfig.DataViewColumns = oConfig.DataViewColumns;
    
    return oRetConfig;
  }


}

