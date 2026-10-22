import { Component, OnInit } from '@angular/core';
import { IonRouterOutlet, IonApp} from '@ionic/angular';
import { RouterOutlet } from '@angular/router';
import { SidebarComponent } from "../sidebar/sidebar.component";
import { Router, NavigationEnd } from '@angular/router';
import { ChangeDetectorRef } from '@angular/core';

@Component({
  selector: 'app-domain',
  templateUrl: './domain.component.html',
  styleUrls: ['./domain.component.scss'],
  standalone: true,
  imports: [IonApp, IonRouterOutlet,]
})
export class DomainComponent  implements OnInit {

  constructor(private router: Router, private cdr: ChangeDetectorRef) {}

  ngOnInit() {
    
  }
}
