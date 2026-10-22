import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GRNviewlistComponent } from './grnviewlist.component';

describe('GRNviewlistComponent', () => {
  let component: GRNviewlistComponent;
  let fixture: ComponentFixture<GRNviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GRNviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GRNviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
