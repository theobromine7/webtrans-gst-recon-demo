import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RepairReceiveViewListComponent } from './repair-receive-view-list.component';

describe('RepairReceiveViewListComponent', () => {
  let component: RepairReceiveViewListComponent;
  let fixture: ComponentFixture<RepairReceiveViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RepairReceiveViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RepairReceiveViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
