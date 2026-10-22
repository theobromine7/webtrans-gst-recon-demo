import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VehicalTypeViewlistComponent } from './vehical-type-viewlist.component';

describe('VehicalTypeViewlistComponent', () => {
  let component: VehicalTypeViewlistComponent;
  let fixture: ComponentFixture<VehicalTypeViewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VehicalTypeViewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(VehicalTypeViewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
