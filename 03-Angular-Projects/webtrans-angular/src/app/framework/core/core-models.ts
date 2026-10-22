import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';

export enum ControlType {
	Html,
	TelrikJqCombo,
	Dummy
}
export enum KeyUpCodes {
	Del = 46
}

export class ObjectDateTime {
	EntryFormat: string;
	EntryValue: string;
	SqlValue: string

	constructor(EntryFormat: string, EntryValue: string, SqlValue: string) {
		this.EntryFormat = EntryFormat;
		this.EntryValue = EntryValue;
		this.SqlValue = SqlValue;
	}
}

export class EnableDisableEntry {
	ControlType: ControlType;
	Condition: string;

	constructor(ControlType: ControlType, Condition: string) {
		this.ControlType = ControlType;
		this.Condition = Condition;
	}
}

export enum MsgType {
	Error = "Error",
	Warning = "Warning",
	Info = "Info"
}

export interface InputFile {
	DOC: string;
	fileName: string;
	fileType: string;
	base64: string;
}

export interface DisplayFile {
	DOC: string;
	fileName: string;
	mimeType: string;
	safeUrl: SafeResourceUrl;
	base64: string;
	isImage: boolean;
	isPdf: boolean;
}
export interface ScannedDocInfo {
	Filtered: boolean,
	DocNo: string,
	Index: number
} 

export class AppDropdownListElement
{
	 Code: string;
	 Text: string;
	 RefText:string;
	 IsDefault: boolean;
	 Position: number;
}
export interface ObjectReference {
	Code: string,
	Text: string
}

export interface CoreSessionData {
	NewSessionId: string,
	LegacySessionId: string,
	SecurityToken: string,
	UniqueDataSubmitId: string,
}

export interface LogisticSessionData {
	CoreSessionData: CoreSessionData,
	LoginBranch: ObjectReference,
	LoginAccount: ObjectReference,
	LoginDept: ObjectReference,
	LoginUser: ObjectReference,
	LoginUserAccessClass: ObjectReference,
	LoginGodown: ObjectReference,
	FinancialYear: string,
	CustomData: any
}

export interface GridReportParameters {
  ReportName: string,
  ReportSqlParameters: string,
  ReportApiContext: string,
  ReportLogicalSqlId: string,
  ReportDisplayColumns: string,
  ReportUniqueField: string
  ReportResultData: string,
  ReportUseAllData: string
}

export enum GridReportApiContext {
  RunReportOnly,
  RunReportAndExportCsv,
  ExportCsvFromClientData
}

interface GridReportResponse {
  ReportResultData: string,
  ReportExportCsvUrl: string
}

export class CoreSessionService {
	constructor() {
	}

	public static getDefaultValue(): CoreSessionData {
		let oRetValue: CoreSessionData = {
			NewSessionId: "",
			LegacySessionId: "",
			SecurityToken: "",
			UniqueDataSubmitId: "",
		}
		return oRetValue;
	}

}

export class ApiInvokeEnvelop {
}