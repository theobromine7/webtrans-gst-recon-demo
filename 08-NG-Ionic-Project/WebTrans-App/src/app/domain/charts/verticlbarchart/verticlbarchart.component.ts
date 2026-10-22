import { Component, OnInit } from '@angular/core';
//import { NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';
import { FormsModule } from '@angular/forms';
import { BrowserAnimationsModule } from '@angular/platform-browser/animations';
import { NgxChartsModule } from '@swimlane/ngx-charts';
import { single } from './data';

@Component({
  selector: 'app-verticlbarchart',
  templateUrl: './verticlbarchart.component.html',
  styleUrls: ['./verticlbarchart.component.scss'],
  standalone: true,
  imports:[NgxChartsModule, BrowserAnimationsModule, FormsModule, BrowserModule],
})
export class VerticlbarchartComponent  implements OnInit {

  

  ngOnInit() {}
 // single: any[];
  //multi: any[];

  view: any[] = [700, 400];

  // options
  showXAxis = true;
  showYAxis = true;
  gradient = false;
  showLegend = true;
  showXAxisLabel = true;
  xAxisLabel = 'Country';
  showYAxisLabel = true;
  yAxisLabel = 'Population';

  colorScheme = {
    domain: ['#5AA454', '#A10A28', '#C7B42C', '#AAAAAA']
  };

  constructor() {
    Object.assign(this, { single })
  }

  // onSelect(event) {
  //   console.log(event);
  // }

}
