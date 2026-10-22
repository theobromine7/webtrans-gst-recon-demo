import { Injectable } from '@angular/core';
import { LogisticSessionData, ObjectDateTime, ObjectReference } from '../core/core-models';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
//import { error } from 'console';

@Injectable({
  providedIn: 'root'
})

export class UtilityService {
  constructor(private http: HttpClient) { }

  public getLocalIP(): Promise<string[]> {
    return new Promise((resolve, reject) => {
      const ipList: string[] = [];
      const rtcPeerConnection = new RTCPeerConnection({
        iceServers: [{ urls: "stun:stun.l.google.com:19302" }]
      });

      rtcPeerConnection.createDataChannel("");
      rtcPeerConnection.createOffer().then(offer => rtcPeerConnection.setLocalDescription(offer));

      rtcPeerConnection.onicecandidate = (event) => {
        if (event.candidate && event.candidate.candidate) {
          const ipMatch = event.candidate.candidate.match(
            /([0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3})/
          );
          if (ipMatch && ipMatch[1] && !ipList.includes(ipMatch[1])) {
            ipList.push(ipMatch[1]);
          }
        } else {
          resolve(ipList);
        }
      };

      setTimeout(() => {
        resolve(ipList); // Resolve with whatever IPs were found
      }, 5000); // Timeout to prevent waiting indefinitely
    });
  }
  public static getLegacySessionIdFromUrl(): string {
    let sRetValue: string = '', sAngularFrameUrl: string = window.location.href;

    try {
      sRetValue = sAngularFrameUrl.split('?')[1].split('&')[0].split('=')[1];
    } catch {
      console.log("getLegacySessionIdFromUrl() Error in parse of legacy session id");
    }
    return sRetValue;
  }
  public static getUniqueToken(nSize: number): string {
    var sPossibleChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ!/&^$@*#%?<>abcdefghijklmnopqrstuvwxyz0123456789', sToken = '';
    for (var i = 0; i < nSize; i++) {
      sToken += sPossibleChars.charAt(Math.floor(Math.random() * sPossibleChars.length));
    }
    return sToken;
  }
  /* returns random temp row id number for inserts done at client side, at back end this temp row id is changed to actual DB row id */
  public static getRandomRowId(): number {
    let nMin: number = 2000000000, nMax: number = 2147483647;
    return Math.floor(Math.random() * (nMax - nMin)) + nMin;
  }
  public static getAppDropdownListElementByRefText(oDropdownListData: any, sListRefText: string, sElmRefText: string): any {
    let aListData: any[] = [],
      oRetValue: any = { "Code": "-1", "Text": "Please Select", "RefText": "PLEASE SELECT", "IsDefault": false, "Position": 0 };

    try {
      aListData = oDropdownListData[sListRefText];
      aListData.forEach(oDropdownElement => {
        if (oDropdownElement.RefText === sElmRefText) {
          oRetValue = oDropdownElement;
        }
      });
    } catch (oError) {
      if (oError instanceof Error) {
        console.log(oError.message)
      }
    }
    return oRetValue;
  }
  public static getAppDropdownListElementByCode(oDropdownListData: any, sListRefText: string, sCode: string): any {
    let aListData: any[] = [],
      oRetValue: any = { "Code": "-1", "Text": "Please Select", "RefText": "PLEASE SELECT", "IsDefault": false, "Position": 0 };

    try {
      aListData = oDropdownListData[sListRefText];
      aListData.forEach(oDropdownElement => {
        if (oDropdownElement.Code === sCode) {
          oRetValue = oDropdownElement;
        }
      });
    } catch (oError) {
      if (oError instanceof Error) {
        console.log(oError.message + ',' + sListRefText + ',' + sCode);
      }
    }
    return oRetValue;
  }
  public static extractSubObjectByFields(oFullDataObject: any, sFieldsToExtract: string): any {
    var aDataFields: string[] = sFieldsToExtract.split(','), oSubDataObject: any = {};
    aDataFields.forEach(function (sField, nIndex) { oSubDataObject[sField] = oFullDataObject[sField]; });
    return JSON.parse(JSON.stringify(oSubDataObject));
  }
  public static getDataRecordIndexByRowId(nRowId: number, aDataRecords: any[]): number {
    let nIndexOfRecord: number = -1;

    aDataRecords.some(function (oDataRecord, nIndex, aArray) {
      let lFound = (oDataRecord.RowId === nRowId) ? true : false;

      if (lFound) {
        nIndexOfRecord = nIndex;
      }
      return lFound;
    });

    return nIndexOfRecord;
  }
  public static getTodayDateAsSqlString(): string {
    let oDate: Date = new Date(), sRetValue: string = '';
    const padStart = (value: number): string =>
      value.toString().padStart(2, '0');

    sRetValue = `${oDate.getFullYear()}/${padStart(oDate.getMonth() + 1)}/${padStart(oDate.getDate())}`;

    return sRetValue;
  };
  public static convertEntryDateToSqlString(sEntryDateStr: string): string {
    let aDateParts: string[] = [], sSqlDateStr: string = '';

    if (sEntryDateStr !== null) {
      aDateParts = sEntryDateStr.split('/');
      sSqlDateStr = aDateParts[2] + '/' + aDateParts[1] + '/' + aDateParts[0];
    }
    return sSqlDateStr;
  };
  public static convertJsonDateToSqlDateString(sJsonDateString: string): string {
    let sRetValue: string = '';

    if (sJsonDateString === null) {
      sRetValue = '';
    } else if ((sJsonDateString.length > 10) && (sJsonDateString.substring(10, 11) === 'T')) {
      sRetValue = sJsonDateString.substring(0, 10).replace('-', '/').replace('-', '/');
    } else {
      sRetValue = '';
    }
    return sRetValue;
  }
  public static isDateStringValid(sDateAsString: string): boolean {
    const oDateFormatRegex: RegExp = new RegExp("^(3[01]|[12][0-9]|0?[1-9])/(1[0-2]|0?[1-9])/(?:[0-9]{2})?[0-9]{4}$");
    let lIsValidDate: boolean = false,
      aDateParts: string[] = [], nMonthDays: number = 0,
      nDay: number = 0, nMonth: number = 0, nYear: number = 0;
    const aDaysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    //sDateAsString = (sDateAsString.indexOf('-') > -1) ? sDateAsString.replace('-','/').replace('-','/') : sDateAsString;

    if (oDateFormatRegex.test(sDateAsString)) {
      aDateParts = sDateAsString.split('/');

      if (aDateParts.length === 3) {
        let sDay: string = aDateParts[0].trim(), sMonth: string = aDateParts[1].trim();

        if (sDay.length === 2 && sMonth.length === 2) {
          nDay = parseInt(sDay);
          nMonth = parseInt(sMonth);
          nYear = parseInt(aDateParts[2]);

          if (nMonth > 0 && nMonth < 13) {
            nMonthDays = aDaysInMonth[nMonth - 1];
            if ((nMonth == 2) && ((!(nYear % 4) && nYear % 100) || !(nYear % 400))) {
              nMonthDays = 29;
            }
            if (nDay >= 1 && nDay <= nMonthDays) {
              lIsValidDate = true;
            }
          }
        }
      }
    }
    return lIsValidDate;
  }
  /* Validate date time string given as input take format from ObjectDateTime 'dd/mm/yyyy' or 'dd/mm/yyyy hh:mm' as basis */
  public static isDateTimeStringValid(oDateTime: ObjectDateTime): boolean {
    let lIsValidDateTime: boolean = false, aDateTimeParts: string[] = [],
      lIsDateAndTime: boolean = (oDateTime.EntryFormat.length > 10) ? true : false;
    const oDateTimeFormatRegex: RegExp = new RegExp("^(3[01]|[12][0-9]|0?[1-9])/(1[0-2]|0?[1-9])/(?:[0-9]{2})?[0-9]{4} (2[0-3]|[01][0-9]):([0-5][0-9])$");

    if (lIsDateAndTime) {
      if (oDateTimeFormatRegex.test(oDateTime.EntryValue)) {
        aDateTimeParts = oDateTime.EntryValue.split(' ');
        lIsValidDateTime = UtilityService.isDateStringValid(aDateTimeParts[0]);
      }
    } else {
      lIsValidDateTime = UtilityService.isDateStringValid(oDateTime.EntryValue);
    }
    return lIsValidDateTime;
  }

  public static isAdminUser(oLogisticSessionData: LogisticSessionData): boolean {
    let oLoginUserAccessClass: ObjectReference = oLogisticSessionData.LoginUserAccessClass,
      lRetValue: boolean = (oLoginUserAccessClass.Text.toUpperCase() === 'ADMIN') ? true : false;

    return lRetValue;
  }

  public static validateVehicleNumber(vehicleNo: string): string | null {

    if (!vehicleNo) {
      return null;
    }

    const vNo = vehicleNo.replace(/[-\s]/g, '').toUpperCase();


    const normalVehicleRegex = /^[A-Z]{2}[0-9]{1,2}[A-Z]{0,4}[0-9]{4}$/;

    const defenceRegex = /^DF[A-Z0-9]{6}$/;
    const tempRegex = /^TR[A-Z0-9]{5,}$/;
    const bhutanRegex = /^BP[A-Z0-9]{5,}$/;
    const nepalRegex = /^NP[A-Z0-9]{5,}$/;

    if (
      normalVehicleRegex.test(vNo) ||
      defenceRegex.test(vNo) ||
      tempRegex.test(vNo) ||
      bhutanRegex.test(vNo) ||
      nepalRegex.test(vNo)
    ) {
      return null;
    }

    return "Vehicle format is not correct.";
  }

}
