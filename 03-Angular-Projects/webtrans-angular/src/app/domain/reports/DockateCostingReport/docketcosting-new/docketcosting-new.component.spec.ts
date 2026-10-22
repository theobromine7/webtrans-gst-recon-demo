import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DocketcostingNewComponent } from './docketcosting-new.component';

describe('DocketcostingNewComponent', () => {
  let component: DocketcostingNewComponent;
  let fixture: ComponentFixture<DocketcostingNewComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ DocketcostingNewComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(DocketcostingNewComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
