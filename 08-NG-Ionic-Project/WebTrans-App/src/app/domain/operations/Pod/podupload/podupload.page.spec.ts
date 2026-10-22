import { ComponentFixture, TestBed } from '@angular/core/testing';
import { PoduploadPage } from './podupload.page';

describe('PoduploadPage', () => {
  let component: PoduploadPage;
  let fixture: ComponentFixture<PoduploadPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(PoduploadPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
