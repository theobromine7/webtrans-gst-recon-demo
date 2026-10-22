import { ComponentFixture, TestBed } from '@angular/core/testing';
import { MimeViewerPage } from './mime-viewer.page';

describe('MimeViewerPage', () => {
  let component: MimeViewerPage;
  let fixture: ComponentFixture<MimeViewerPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(MimeViewerPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
