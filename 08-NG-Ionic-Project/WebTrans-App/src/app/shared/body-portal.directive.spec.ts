import { Component } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { BodyPortalDirective } from './body-portal.directive';

/** Host with a conditionally-rendered element carrying the directive. */
@Component({
  standalone: true,
  imports: [BodyPortalDirective],
  template: `@if (open) { <div id="portaled" class="modal-popup" appBodyPortal>sheet</div> }`,
})
class HostComponent {
  open = true;
}

describe('BodyPortalDirective', () => {
  let fixture: ComponentFixture<HostComponent>;

  beforeEach(() => {
    TestBed.configureTestingModule({ imports: [HostComponent] });
    fixture = TestBed.createComponent(HostComponent);
    fixture.detectChanges();
  });

  it('teleports the host element to <body> on init (escapes the scroll container)', () => {
    const el = document.getElementById('portaled');
    expect(el).withContext('element should exist').toBeTruthy();
    // The whole point of the fix: the fixed sheet must be a direct child of <body>,
    // not nested in the page/ion-content scroller that breaks position:fixed on iOS.
    expect(el!.parentElement).toBe(document.body);
  });

  it('removes the host element from the DOM when the view is destroyed (no leak)', () => {
    expect(document.getElementById('portaled')).toBeTruthy();
    fixture.componentInstance.open = false;
    fixture.detectChanges();
    expect(document.getElementById('portaled')).toBeNull();
  });
});
