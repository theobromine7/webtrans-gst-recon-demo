//import { animate, group, query, style, transition, trigger } from '@angular/animations';
import { Component, OnDestroy } from '@angular/core';
import { animate, group, query, style, transition, trigger } from '@angular/animations';

@Component ({
  selector: 'loading',
	template: `		<div id="pause" class="d-flex align-items-center justify-content-center">
									<div id="spinner"></div>
								</div>`,
  styleUrls: ['loading.css']
})

export class slideAnimation {

}

export const slideAnimation1 = trigger('slideAnimation', [
	transition(':increment', group([
	  query(':enter', [
		 style({
			transform: 'translateX(100%)'
		 }),
		 animate('0.5s ease-out', style('*'))
	  ]),
	  query(':leave', [
		 animate('0.5s ease-out', style({
			transform: 'translateX(-100%)'
		 }))
	  ])
	])),
	transition(':decrement', group([
	  query(':enter', [
		 style({
			transform: 'translateX(-100%)'
		 }),
		 animate('0.5s ease-out', style('*'))
	  ]),
	  query(':leave', [
		 animate('0.5s ease-out', style({
			transform: 'translateX(100%)'
		 }))
	  ])
	]))
 ]);
 