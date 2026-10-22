import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DocketTATComponent } from './docket-tat.component';

describe('DocketTATComponent', () => {
  let component: DocketTATComponent;
  let fixture: ComponentFixture<DocketTATComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DocketTATComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DocketTATComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
