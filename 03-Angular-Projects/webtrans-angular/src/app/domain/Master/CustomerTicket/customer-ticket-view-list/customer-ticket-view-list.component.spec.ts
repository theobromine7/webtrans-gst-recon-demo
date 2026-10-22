import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CustomerTicketViewListComponent } from './customer-ticket-view-list.component';

describe('CustomerTicketViewListComponent', () => {
  let component: CustomerTicketViewListComponent;
  let fixture: ComponentFixture<CustomerTicketViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CustomerTicketViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CustomerTicketViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
