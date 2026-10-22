import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FastaguploadComponent } from './fastagupload.component';

describe('FastaguploadComponent', () => {
  let component: FastaguploadComponent;
  let fixture: ComponentFixture<FastaguploadComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FastaguploadComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FastaguploadComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
