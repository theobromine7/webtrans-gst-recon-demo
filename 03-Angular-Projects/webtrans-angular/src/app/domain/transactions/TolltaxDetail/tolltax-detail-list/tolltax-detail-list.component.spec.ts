import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TolltaxdetaillistComponent } from './tolltax-detail-list.component';

describe('TolltaxDetailListComponent', () => {
  let component: TolltaxdetaillistComponent;
  let fixture: ComponentFixture<TolltaxdetaillistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TolltaxdetaillistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TolltaxdetaillistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});



