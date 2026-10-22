import { AppDateTimePipe } from 'src/app/shared/date-time';
import { Component, OnInit, Input } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonContent, IonHeader, IonTitle, IonToolbar, IonGrid, IonText, IonLabel, IonIcon, IonCol, IonRow, IonButton } from '@ionic/angular';
import { addIcons } from 'ionicons';
import { arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, 
  personCircleOutline, pieChartOutline, qrCodeOutline, wallet, searchOutline, downloadOutline, alertCircleOutline, trashOutline, alertSharp, alertCircleSharp, closeCircleOutline } from 'ionicons/icons';
  import { ModalController } from '@ionic/angular';
@Component({
  selector: 'app-alertpage',
  templateUrl: './alertpage.page.html',
  styleUrls: ['./alertpage.page.scss'],
  standalone: true,
  imports: [AppDateTimePipe, IonRow, IonCol, IonIcon, IonGrid, CommonModule, FormsModule]
})
export class AlertpagePage implements OnInit {
  @Input() model: any;
  constructor(private modalController: ModalController) { 
      addIcons({alertCircleSharp,closeCircleOutline,alertSharp,trashOutline,alertCircleOutline}); }

  ngOnInit() {
  }
  dismissModal() {
    this.modalController.dismiss();
  }
  
}
