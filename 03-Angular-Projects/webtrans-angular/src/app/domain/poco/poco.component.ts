import { Component, OnInit,ViewChild,ElementRef } from '@angular/core';

@Component({
  selector: 'app-poco',
  templateUrl: './poco.component.html',
  styleUrls: ['./poco.component.css']
})
export class PocoComponent implements OnInit {

  constructor() { }

  ngOnInit(): void {
  }

  @ViewChild('parentDiv', { static: false }) parentDiv!: ElementRef;
  @ViewChild('childDiv1', { static: false }) childDiv1!: ElementRef;
  @ViewChild('childDiv2', { static: false }) childDiv2!: ElementRef;
  @ViewChild('childDiv3', { static: false }) childDiv3!: ElementRef;
  @ViewChild('childDiv4', { static: false }) childDiv4!: ElementRef;

  moveChildDiv() {
    const parent = this.parentDiv.nativeElement;
    const child = this.childDiv1.nativeElement;

    // Append the child div to the parent div
    parent.appendChild(child);
  }
  moveChildDiv2() {
    const parent = this.parentDiv.nativeElement;
    const child = this.childDiv2.nativeElement;
    // Append the child div to the parent div
    parent.appendChild(child);
  }
 
  moveChildDiv3() {
    const parent = this.parentDiv.nativeElement;
    const child = this.childDiv3.nativeElement;
    // Append the child div to the parent div
    parent.appendChild(child);
  }
  moveChildDiv4() {
    const parent = this.parentDiv.nativeElement;
    const child = this.childDiv4.nativeElement;
    // Append the child div to the parent div
    parent.appendChild(child);
  }
}
