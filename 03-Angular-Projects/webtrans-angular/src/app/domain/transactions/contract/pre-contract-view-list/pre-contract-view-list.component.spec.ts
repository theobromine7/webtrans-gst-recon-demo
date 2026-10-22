import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PreContractViewListComponent } from './pre-contract-view-list.component';

describe('PreContractViewListComponent', () => {
  let component: PreContractViewListComponent;
  let fixture: ComponentFixture<PreContractViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PreContractViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PreContractViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
