import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CaperdashboardComponent } from './caperdashboard.component';

describe('CaperdashboardComponent', () => {
  let component: CaperdashboardComponent;
  let fixture: ComponentFixture<CaperdashboardComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CaperdashboardComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CaperdashboardComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
