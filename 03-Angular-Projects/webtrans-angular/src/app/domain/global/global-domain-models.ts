export interface BaseBranch {
  Code: string;
  Text: string;
  BranchId: string;
  ActiveStatus: number;
}

export interface Ledgers {
  Code: string;
  Text: string;
  ActiveStatus: number;
}
export interface SiteBranch {
  Code: string;
  Text: string;
  BranchId: string;
  ActiveStatus: number;
  BranchType: string;
  ControllingBranchCode: string;
  ControllingBranchText: string;
  IsLoginUserAssigned: number;
}

/* All reports and dashboard classes */
export class DashboardPortletApiParms
{
	PortletId: string;
	LogicalSqlId: string;
	StdSqlParms: string;
	CustomSqlParms: string;
	Options: string;

  constructor(PortletId: string, LogicalSqlId: string, StdSqlParms: string, CustomSqlParms: string, Options: string) {
    this.PortletId = PortletId;
    this.LogicalSqlId = LogicalSqlId;
    this.StdSqlParms = StdSqlParms;
    this.CustomSqlParms = CustomSqlParms;
    this.Options = Options;
  }  
}

export interface ColumnDrilldownSpec {
  navigateType: string;
  navigateTag: string;
  entityRowIdField: string;
  entityDocIdField: string;
}

export interface DashboardDrilldownSpec {
  navigateType: string;
  navigateTag: string;
  portletDataList: any[];
}

export interface ReportViewColumn  {
  headerName: string,
  field: string
  columnDrilldownSpec: ColumnDrilldownSpec
}

export interface DashboardPortletConfig  {
  RowId: number,
  DashboardConfigRowId: number,
  PortletId: string,
  PortletTitle: string,
  PortletType: number,
  LogicalSqlId: string,
  StdSqlParms: string,
  HighlevelDrilldownSpec: string,
  LowlevelDrilldownSpec: string,
  ColumnDefinations: ReportViewColumn[],
  Comments: string,
  CreateDate: string,
  ModifyDate: string
}

export interface ReportDashboardDataConfig  {
	RowId: number,
	ReportId: string,
	ReportType: number,
	Active: boolean,
	Title: string,
	LogicalSqlId: string,
	PageloadMethodName: string,
	Comments: string,
	CreateDate: string,
	ModifyDate: string,
	dashboardPortletsConfig: DashboardPortletConfig[]
}
/* All reports and dashboard classes */
