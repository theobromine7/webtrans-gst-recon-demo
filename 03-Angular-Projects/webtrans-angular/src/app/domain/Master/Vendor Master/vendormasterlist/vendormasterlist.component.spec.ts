import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VendormasterlistComponent } from './vendormasterlist.component';

describe('VendormasterlistComponent', () => {
  let component: VendormasterlistComponent;
  let fixture: ComponentFixture<VendormasterlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VendormasterlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(VendormasterlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
