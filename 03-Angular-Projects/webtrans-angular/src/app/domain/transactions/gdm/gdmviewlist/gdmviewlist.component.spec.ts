import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GdmviewlistComponent } from './gdmviewlist.component';

describe('GdmviewlistComponent', () => {
  let component: GdmviewlistComponent;
  let fixture: ComponentFixture<GdmviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GdmviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GdmviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
