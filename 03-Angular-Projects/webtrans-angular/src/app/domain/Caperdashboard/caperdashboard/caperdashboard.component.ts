import { Component, OnInit } from '@angular/core';

@Component({
  selector: 'app-caperdashboard',
  templateUrl: './caperdashboard.component.html',
  styleUrls: ['./caperdashboard.component.css']
})
export class CaperdashboardComponent implements OnInit {

  constructor() { }
  

  ngOnInit(): void {
    console.log('Dashboard initiated');
  }

  card1 = { title: 'Trip Not Created', number: 0 };
  card2 = { title: 'Initiated', number: 0 };
  card3 = { title: 'Awaiting Approval L1', number: 0 };
  card4 = { title: 'Awaiting Approval L2', number: 0 };
  card5 = { title: 'Return L1', number: 0 };
  card6 = { title: 'Return L2', number: 0 };
  card7 = { title: 'Pending For Unloading', number: 0 };
 // card8 = { title: 'Pending POD', number: 0 };


  orders = [
    { id: 1, product: 'Product A', customer: 'Customer 1', date: '2024-07-13', status: 'Shipped' },
    { id: 2, product: 'Product B', customer: 'Customer 2', date: '2024-07-12', status: 'Pending' },
    { id: 3, product: 'Product C', customer: 'Customer 3', date: '2024-07-11', status: 'Delivered' }
  ];

  fullscreenCard: any = null;
  fullscreenTable: boolean = false;

  showFullscreenCard(card: any) {
    this.fullscreenCard = card;
  }
  updatePickupCount(count: number): void {
    this.card1.number = count;
  }
  updateCompleteCount(count: number): void {
    this.card2.number = count;
  }
  updateLRCount(count: number): void {
    this.card3.number = count;
  }
  updateManifestCount(count: number): void {
    this.card4.number = count;
  }

  updateArrivalCount(count: number): void {
    this.card5.number = count;
  }
  updateLastmileCount(count: number): void {
    this.card6.number = count;
  }
  updateDeliveryCount(count: number): void {
    this.card7.number = count;
  }
  // updatePodCount(count: number): void {
  //   this.card8.number = count;
  // }




  closeFullscreenCard() {
    this.fullscreenCard = null;
  }

  showFullscreenTable() {
    this.fullscreenTable = true;
  }

  closeFullscreenTable() {
    this.fullscreenTable = false;
  }

  handleEmail(card: any) {
    console.log('Email button clicked for card:', card);
    // Add your email handling logic here
  }

  handleWhatsApp(card: any) {
    console.log('WhatsApp button clicked for card:', card);
    // Add your WhatsApp handling logic here
  }

  handleExport(card: any) {
    console.log('Export button clicked for card:', card);
    // Add your export handling logic here
  }

  handleEmailTable() {
    console.log('Email button clicked for table');
    // Add your email handling logic for the table here
  }

  handleWhatsAppTable() {
    console.log('WhatsApp button clicked for table');
    // Add your WhatsApp handling logic for the table here
  }

  handleExportTable() {
    console.log('Export button clicked for table');
    // Add your export handling logic for the table here
  }
}

