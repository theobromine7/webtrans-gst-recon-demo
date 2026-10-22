import { Component, OnInit, Input } from '@angular/core';
import { addIcons } from 'ionicons';
import { arrowForward, briefcaseOutline, businessOutline, calendarOutline, cubeOutline, documentTextOutline, locationOutline, 
  personCircleOutline, pieChartOutline, qrCodeOutline, wallet, searchOutline, downloadOutline } from 'ionicons/icons';

@Component({
  selector: 'app-emptyscreen',
  templateUrl: './emptyscreen.component.html',
  styleUrls: ['./emptyscreen.component.scss'],
})

export class EmptyscreenComponent  implements OnInit {

  @Input() model: any;

  constructor() { 
    addIcons({businessOutline,searchOutline,downloadOutline,calendarOutline,});
  }

  ngOnInit() {}

}
