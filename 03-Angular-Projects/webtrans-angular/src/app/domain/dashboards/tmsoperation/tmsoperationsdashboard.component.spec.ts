import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TmsoperationsdashboardComponent } from './tmsoperationsdashboard.component';

describe('TmsoperationsdashboardComponent', () => {
  let component: TmsoperationsdashboardComponent;
  let fixture: ComponentFixture<TmsoperationsdashboardComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TmsoperationsdashboardComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TmsoperationsdashboardComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
