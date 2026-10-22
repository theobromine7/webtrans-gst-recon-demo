import { ComponentFixture, TestBed } from '@angular/core/testing';

import { OTCinwardviewlistComponent } from './otcinwardviewlist.component';

describe('OTCinwardviewlistComponent', () => {
  let component: OTCinwardviewlistComponent;
  let fixture: ComponentFixture<OTCinwardviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ OTCinwardviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(OTCinwardviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
