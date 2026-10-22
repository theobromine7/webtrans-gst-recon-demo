import { Pipe, PipeTransform } from '@angular/core';

const DATA_STATE_DELETE: number = -1;

@Pipe({ name: 'nondeletedrecordsFilter' })
export class NonDeletedRecordsFilter implements PipeTransform {
  transform(aJwfDataRecords: any[]): any[] {
    console.log('called from non deleted filter ' + aJwfDataRecords.length);
    if (!aJwfDataRecords) {
      return [];
    }

    return aJwfDataRecords.filter(oJwfDataRecord => {
      return (oJwfDataRecord.DataState.DBAction !== DATA_STATE_DELETE);
    });
  }
}