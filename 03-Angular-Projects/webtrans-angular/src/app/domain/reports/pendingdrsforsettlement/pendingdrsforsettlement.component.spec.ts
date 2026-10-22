import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingdrsforsettlementComponent } from './pendingdrsforsettlement.component';

describe('PendingdrsforsettlementComponent', () => {
  let component: PendingdrsforsettlementComponent;
  let fixture: ComponentFixture<PendingdrsforsettlementComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingdrsforsettlementComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingdrsforsettlementComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
