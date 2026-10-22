import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DockettatviewlistComponent } from './dockettatviewlist.component';

describe('DockettatviewlistComponent', () => {
  let component: DockettatviewlistComponent;
  let fixture: ComponentFixture<DockettatviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DockettatviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DockettatviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
