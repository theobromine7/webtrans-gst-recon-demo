import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ChargeTemplateViewListComponent } from './charge-template-view-list.component';

describe('ChargeTemplateViewListComponent', () => {
  let component: ChargeTemplateViewListComponent;
  let fixture: ComponentFixture<ChargeTemplateViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ChargeTemplateViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ChargeTemplateViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
