import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonContent, IonHeader, IonTitle, IonToolbar, IonList, IonItem, IonInput, IonButton, IonIcon, IonLabel, IonText } from '@ionic/angular';

@Component({
  selector: 'app-testcomp',
  templateUrl: './testcomp.page.html',
  styleUrls: ['./testcomp.page.scss'],
  standalone: true,
  imports: [IonContent, IonHeader, IonTitle, IonToolbar, CommonModule, FormsModule]
})
export class TestcompPage implements OnInit {

  isOpenPopEmployee: boolean = false;
  selectedEmployee: any;
  employeItems: string[] = ['Bilal sadiq', 'Asad awan', 'Aqib khan', 'Ibni Amin', ' Arslan Shaiq','Abdul Basit'];
  filteredEmployee: string[] = this.employeItems;
  
 
  searchTerm: string = '';
  items: string[] = [
    'Apple',
    'Banana',
    'Cherry',
    'Date',
    'Elderberry',
    'Fig',
    'Grape',
    'Honeydew',
    'Apple',
    'Banana',
    'Cherry',
    'Date',
    'Elderberry',
    'Fig',
    'Grape',
    'Honeydew',
    'Apple',
    'Banana',
    'Cherry',
    'Date',
    'Elderberry',
    'Fig',
    'Grape',
    'Honeydew',
    'Apple',
    'Banana',
    'Cherry',
    'Date',
    'Elderberry',
    'Fig',
    'Grape',
    'Honeydew',
  ];
  filteredItems: string[] = [];
myDate: any;
visibleRows: boolean[] = [];
records = [
  { name: 'Record 1', showDetails: false },
  { name: 'Record 2', showDetails: false },
  { name: 'Record 3', showDetails: false }
];

  constructor() {
    this.filteredItems = [...this.items];
  }
  ngOnInit(): void {
    throw new Error('Method not implemented.');
  }

  filterList() {
    const searchText = this.searchTerm.toLowerCase();
    this.filteredItems = this.items.filter((item) =>
      item.toLowerCase().includes(searchText)
    );
  }


  toggleAdditionalInfo(index: number): void {
    this.records[index].showDetails = !this.records[index].showDetails;
  }

  presentPopEmployee() {
    this.isOpenPopEmployee = true;
  }
  
  selectedInEmloyee(item: string) {
    this.selectedEmployee = item;
    this.isOpenPopEmployee = false;
  }
  
  filterEmployee(event: any) {
    this.isOpenPopEmployee = true
    const val = event.target.value;
    if (val && val.trim() !== '') {
      this.filteredEmployee = this.employeItems.filter(item => item.toLowerCase().includes(val.toLowerCase()));
    } else {
      this.filteredEmployee = this.employeItems;
    }
  }

}
