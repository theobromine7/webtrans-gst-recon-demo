import { Component, OnInit } from '@angular/core';
import { IonRouterOutlet, IonApp } from "@ionic/angular";

@Component({
  selector: 'app-auth',
  templateUrl: './auth.component.html',
  styleUrls: ['./auth.component.scss'],
  standalone: true, // Marking the component as standalone
  imports: [IonApp, IonRouterOutlet] // Import IonRouterOutlet here
})
export class AuthComponent  implements OnInit {

  constructor() { }

  ngOnInit() {}

}

