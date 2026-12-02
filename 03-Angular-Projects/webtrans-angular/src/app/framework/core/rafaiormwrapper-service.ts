import { DatePipe } from '@angular/common';
import { Injectable } from '@angular/core';
import { formatDate } from '@angular/common';

// Used internally only component type script code should use exposed methods only
enum RafaiOrmDBActionState {
	Create = 0,
	Read = 1,
	Update = 2,
	Delete = 3
}

@Injectable({
	providedIn: 'root'
})

export class RafaiOrmWrapper {

	constructor() { }

	public getNonDeletedDataRecords(aDataRecords: any[]): any[] {
		let aNonDeletedDataRecords: any[] = [];

		aDataRecords.forEach(oDataRecord => {
			if (oDataRecord.DataState.DBAction !== RafaiOrmDBActionState.Delete) {
				aNonDeletedDataRecords.push(oDataRecord);
			}
		});

		return aNonDeletedDataRecords;
	}
	public markOrDeleteDataRecord(nIndexOfRecord: number, aDataRecords: any[]): void {
		let oDataRecord: any = aDataRecords[nIndexOfRecord];

		// Is existing record (in database)? then mark it for delete in next save 
		if (
			(oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Read) ||
			(oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Update)
		) {
			oDataRecord.DataState.DBAction = RafaiOrmDBActionState.Delete;

			// Is new record (still not in database)? then physically delete it from record array	
		} else if (oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Create) {
			if (nIndexOfRecord > -1) {
				aDataRecords.splice(nIndexOfRecord, 1);
			}
		}
	}
	public markOrDeleteDataRecord1(oDataRecord: any, aDataRecords: any[]): void {
		let nRowId: number = oDataRecord.RowId, nIndexOfRecord: number = -1;

		// Is existing record (in database)? then mark it for delete in next save 
		if (
			(oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Read) ||
			(oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Update)
		) {
			oDataRecord.DataState.DBAction = RafaiOrmDBActionState.Delete;

			// Is new record (still not in database)? then physically delete it from record array	
		} else if (oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Create) {
			aDataRecords.some(function (oDataRecord, nIndex, aArray) {
				let lFound = (oDataRecord.RowId === nRowId) ? true : false;

				if (lFound) {
					nIndexOfRecord = nIndex;
				}
				return lFound;
			});

			if (nIndexOfRecord > -1) {
				aDataRecords.splice(nIndexOfRecord, 1);
			}
		}
	}
	public isDataRecordMarkedAsDeleted(oDataRecord: any): boolean {
		return (oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Delete) ? true : false;
	}
	public markDataRecordAsUpdated(oDataRecord: any): void {
		if (oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Read) {
			oDataRecord.DataState.DBAction = RafaiOrmDBActionState.Update;
		}
	}
	public markDataRecordAsCreate(oDataRecord: any): void {
		if (oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Read) {
			oDataRecord.DataState.DBAction = RafaiOrmDBActionState.Create;
		}
	}
	public isDataRecordMarkedAsCreate(oDataRecord: any): boolean {
		return (oDataRecord.DataState.DBAction === RafaiOrmDBActionState.Create) ? true : false;
	}
	public isDateColumn(header: string): boolean {
		return /\bdate\b/i.test(header) || /date/i.test(header);
	}
	public parseDateString(value: any): Date | null {
		//const trimmed = value.trim();
		if (value instanceof Date) return value;

		if (typeof value !== 'string') return null;
	
		const trimmed = value.trim();
		if (!trimmed) return null;
	
		const patterns = [
			{
				regex: /^(\d{2})-(\d{2})-(\d{4}) (\d{2}):(\d{2})$/, // DD-MM-YYYY HH:mm
				parser: (d: RegExpMatchArray) =>
					new Date(
						Number(d[3]),
						Number(d[2]) - 1,
						Number(d[1]),
						Number(d[4]),
						Number(d[5])
					)
			},
			{
				regex: /^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})(?::(\d{2}))?$/, // YYYY-MM-DD HH:mm[:ss]
				parser: (d: RegExpMatchArray) =>
					new Date(
						Number(d[1]),
						Number(d[2]) - 1,
						Number(d[3]),
						Number(d[4]),
						Number(d[5]),
						d[6] ? Number(d[6]) : 0
					)
			},
			{
				regex: /^(\d{2})\/(\d{2})\/(\d{4})$/, // DD/MM/YYYY
				parser: (d: RegExpMatchArray) =>
					new Date(Number(d[3]), Number(d[2]) - 1, Number(d[1]))
			},
			{
				// DD/MM/YYYY HH:mm[:ss] [AM|PM] - culture specific format returned by combo dialogs
				regex: /^(\d{1,2})[\/](\d{1,2})[\/](\d{4})(?:[ ,]+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(am|pm)?)?$/i,
				parser: (d: RegExpMatchArray) => {
					let nHours = d[4] ? Number(d[4]) : 0;
					const sMeridiem = (d[7] || '').toLowerCase();

					if (sMeridiem === 'pm' && nHours < 12) { nHours += 12; }
					if (sMeridiem === 'am' && nHours === 12) { nHours = 0; }

					return new Date(
						Number(d[3]),
						Number(d[2]) - 1,
						Number(d[1]),
						nHours,
						d[5] ? Number(d[5]) : 0,
						d[6] ? Number(d[6]) : 0
					);
				}
			},
			{
				regex: /^(\d{4})-(\d{2})-(\d{2})$/, // YYYY-MM-DD
				parser: (d: RegExpMatchArray) =>
					new Date(Number(d[1]), Number(d[2]) - 1, Number(d[3]))
			}
		];

		for (const pattern of patterns) {
			const match = trimmed.match(pattern.regex);
			if (match) {
				const date = pattern.parser(match);
				return isNaN(date.getTime()) ? null : date;
			}
		}

		// Fallback
		const fallback = new Date(trimmed);
		return isNaN(fallback.getTime()) ? null : fallback;
	}
	public formatDateForDatetimeLocal(date: Date): string {
		const pad = (n: number) => n.toString().padStart(2, '0');
		return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(date.getHours())}:${pad(date.getMinutes())}`;
	}
	// public formatDisplayDate(dateInput: any): string {
	// 	if (!dateInput) return '';

	// 	let date: Date;

	// 	if (dateInput instanceof Date) {
	// 		date = dateInput;
	// 	} else {
	// 		date = this.parseDateString(dateInput);
	// 		if (!date) return '';
	// 	}

	// 	if (isNaN(date.getTime())) return '';

	// 	// Check for default "01-01-1900"
	// 	if (
	// 		date.getFullYear() === 1900 &&
	// 		date.getMonth() === 0 &&
	// 		date.getDate() === 1
	// 	) {
	// 		return '';
	// 	}

	// 	// Manual formatting to dd.MM.yyyy hh:mm AM/PM
	// 	const pad = (n: number) => n.toString().padStart(2, '0');

	// 	const day = pad(date.getDate());
	// 	const month = pad(date.getMonth() + 1);
	// 	const year = date.getFullYear();

	// 	let hours = date.getHours();
	// 	const minutes = pad(date.getMinutes());

	// 	const ampm = hours >= 12 ? 'PM' : 'AM';
	// 	hours = hours % 12;
	// 	hours = hours ? hours : 12; // 0 => 12
	// 	const hourStr = pad(hours);

	// 	return `${day}-${month}-${year} ${hourStr}:${minutes} ${ampm}`;
	// }
	public formatDisplayDate(dateInput: any): string {
		if (!dateInput) return '';
	
		let date: Date;
	
		if (dateInput instanceof Date) {
			date = dateInput;
		} else {
			date = this.parseDateString(dateInput);
			if (!date) return '';
		}
	
		if (isNaN(date.getTime())) return '';
	
		// Check for default "01-01-1900"
		if (
			date.getFullYear() === 1900 &&
			date.getMonth() === 0 &&
			date.getDate() === 1
		) {
			return '';
		}
	
		const pad = (n: number) => n.toString().padStart(2, '0');
		const day = pad(date.getDate());
		const month = pad(date.getMonth() + 1);
		const year = date.getFullYear();
	
		const hours = date.getHours();
		const minutes = date.getMinutes();
	
		// ✅ If time is exactly midnight, return only date
		if (hours === 0 && minutes === 0) {
			return `${day}-${month}-${year}`;
		}
	
		// 🕒 Otherwise, include time
		const ampm = hours >= 12 ? 'PM' : 'AM';
		let hour12 = hours % 12;
		hour12 = hour12 ? hour12 : 12; // 0 => 12
		const hourStr = pad(hour12);
		const minuteStr = pad(minutes);
	
		return `${day}-${month}-${year} ${hourStr}:${minuteStr} ${ampm}`;
	}
	
	public formatInputDateTime(dateTimeInput: any): string {
		if (!dateTimeInput) return '';

		let dateObj: Date;

		// If the input is already a Date object
		if (dateTimeInput instanceof Date) {
			dateObj = dateTimeInput;
		}
		// If input is a string, parse it to a Date object
		else {
			dateObj = new Date(dateTimeInput);
		}

		// Check if date is invalid
		if (isNaN(dateObj.getTime())) {
			return '';
		}

		// Convert to 'YYYY-MM-DDTHH:MM' format (datetime-local input compatible)
		const year = dateObj.getFullYear();
		const month = String(dateObj.getMonth() + 1).padStart(2, '0'); // Months are 0-based
		const day = String(dateObj.getDate()).padStart(2, '0');
		const hours = String(dateObj.getHours()).padStart(2, '0');
		const minutes = String(dateObj.getMinutes()).padStart(2, '0');

		return `${year}-${month}-${day}T${hours}:${minutes}`;
	}
	public formatInputDateTimeWithSeconds(dateTimeInput: any): string {
		if (!dateTimeInput) return '';
  
		let dateObj: Date;
  
		// If the input is already a Date object
		if (dateTimeInput instanceof Date) {
			 dateObj = dateTimeInput;
		}
		// If input is a string, parse it to a Date object
		else {
			 dateObj = new Date(dateTimeInput);
		}
  
		// Invalid date check
		if (isNaN(dateObj.getTime())) {
			 return '';
		}
  
		const year = dateObj.getFullYear();
		const month = String(dateObj.getMonth() + 1).padStart(2, '0');
		const day = String(dateObj.getDate()).padStart(2, '0');
		const hours = String(dateObj.getHours()).padStart(2, '0');
		const minutes = String(dateObj.getMinutes()).padStart(2, '0');
		const seconds = String(dateObj.getSeconds()).padStart(2, '0');
  
		// 👉 YYYY-MM-DDTHH:mm:ss
		return `${year}-${month}-${day}T${hours}:${minutes}:${seconds}`;
  }
  
	public formatDateOnly(date: any): string {
		if (!date) return '';
		const d = new Date(date);
		const year = d.getFullYear();
		const month = ('0' + (d.getMonth() + 1)).slice(-2);
		const day = ('0' + d.getDate()).slice(-2);
		return `${year}-${month}-${day}`; // <- format required by <input type="date">
	}
	public formatTimeOnly(time: any): string {
		if (!time) return '';
  
		const d = new Date(time);
  
		const hours = ('0' + d.getHours()).slice(-2);
		const minutes = ('0' + d.getMinutes()).slice(-2);
		const seconds = ('0' + d.getSeconds()).slice(-2);
  
		return `${hours}:${minutes}:${seconds}`; // SQL TIME / backend safe
  }

}

