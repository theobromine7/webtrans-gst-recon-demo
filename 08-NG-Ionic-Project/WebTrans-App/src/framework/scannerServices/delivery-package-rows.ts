export function deliveryQuantity(row:any):number {
 const quantity=Number(row?.LrQuantity??row?.LrTotalQuantity??row?.TotalQuantity??0);
 return Number.isSafeInteger(quantity)&&quantity>0?quantity:0;
}
/** Quantity must come from the loaded API graph or eligible LR lookup, never a sticker. */
export function deliveryPackageRows(entity:any):any[]{
 const rows=entity?.PodEntryDetail||[];
 for(const row of rows)if(row.LrQuantity===undefined)row.LrQuantity=deliveryQuantity(row);
 return rows;
}
