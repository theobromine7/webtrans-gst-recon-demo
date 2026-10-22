import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PoduploadComponent } from './podupload.component';

describe('PoduploadComponent', () => {
  let component: PoduploadComponent;
  let fixture: ComponentFixture<PoduploadComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PoduploadComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PoduploadComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
