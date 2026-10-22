import { ComponentFixture, TestBed } from '@angular/core/testing';

import { HsnmasterlistComponent } from './hsnmasterlist.component';

describe('HsnmasterlistComponent', () => {
  let component: HsnmasterlistComponent;
  let fixture: ComponentFixture<HsnmasterlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ HsnmasterlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(HsnmasterlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
