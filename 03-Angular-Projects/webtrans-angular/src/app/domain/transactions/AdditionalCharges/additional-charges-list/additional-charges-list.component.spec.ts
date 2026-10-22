import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AdditionalChargesListComponent } from './additional-charges-list.component';

describe('AdditionalChargesListComponent', () => {
  let component: AdditionalChargesListComponent;
  let fixture: ComponentFixture<AdditionalChargesListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AdditionalChargesListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AdditionalChargesListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
