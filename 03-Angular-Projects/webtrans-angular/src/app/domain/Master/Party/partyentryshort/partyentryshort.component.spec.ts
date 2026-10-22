import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PartyentryshortComponent } from './partyentryshort.component';

describe('PartyentryshortComponent', () => {
  let component: PartyentryshortComponent;
  let fixture: ComponentFixture<PartyentryshortComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PartyentryshortComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PartyentryshortComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
