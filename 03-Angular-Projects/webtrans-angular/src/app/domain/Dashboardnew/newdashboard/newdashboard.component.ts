import { Component, OnInit } from '@angular/core';
import { ActivatedRoute } from '@angular/router';

@Component({
  selector: 'app-newdashboard',
  templateUrl: './newdashboard.component.html',
  styleUrls: ['./newdashboard.component.css']
})
export class NewdashboardComponent implements OnInit {

  constructor(private route: ActivatedRoute) { }
  

  ngOnInit(): void {
    console.log('Dashboard initiated');
    this.route.queryParams.subscribe(params => {
      const sessionId = params['LegacySessionId'];
      console.log("New Session ID:", sessionId);
  
      // 🔥 Refresh dashboard when new session ID arrives
      this.refreshDashboard();
    });
  }
  refreshDashboard() {
    console.log("Dashboard refreshed due to new session ID");
  
    // Call all your child counts again
    this.card1.number = 0;
    this.card2.number = 0;
    this.card3.number = 0;
    this.card4.number = 0;
    this.card5.number = 0;
    this.card6.number = 0;
    this.card7.number = 0;
    this.card8.number = 0;
  
    // If you fetch data from API, call API here again
    // this.loadDashboardData();
  }
  card1 = { title: 'Pending Pickup', number: 0 };
  card2 = { title: 'Pickup Complete', number: 0 };
  card3 = { title: 'Pending LR', number: 0 };
  card4 = { title: 'Pending Manifest', number: 0 };
  card5 = { title: 'Pending Arrival', number: 0 };
  card6 = { title: 'Pending LastMile', number: 0 };
  card7 = { title: 'Pending Delivery', number: 0 };
  card8 = { title: 'Pending POD', number: 0 };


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
  updatePodCount(count: number): void {
    this.card8.number = count;
  }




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

