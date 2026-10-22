import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PartyentryComponent } from './partyentry.component';

describe('PartyentryComponent', () => {
  let component: PartyentryComponent;
  let fixture: ComponentFixture<PartyentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PartyentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PartyentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
