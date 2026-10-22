import { Component, OnInit, AfterViewInit, ViewChild, ViewContainerRef } from '@angular/core';

let oGbShipmentData: any = {};
let oMyEvents: any = {};

@Component({
  selector: 'app-shipmentdata',
  templateUrl: './shipmentdata.component.html',
  styleUrls: ['./shipmentdata.component.css']
})
export class ShipmentdataComponent implements OnInit {

  constructor() { }

  sSampleTitle: string = ' Initial value';

  ngOnInit(): void {
    console.log('Child ngOnInit() from ShipmentdataComponent');
    oGbShipmentData = this;
    oMyEvents = { 
      "changeTitle": oGbShipmentData.changeTitle
    }
    oGbShipmentData.exportedEvents = oMyEvents;
  }
  
  ngAfterViewChecked() {    
    console.log('Child ngAfterViewChecked() from ShipmentdataComponent');    
  }

  changeTitle(oEvent: any) {
    oGbShipmentData.sSampleTitle = " Title changed via click";
  }

}
