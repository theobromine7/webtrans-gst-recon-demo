import { ComponentFixture, TestBed } from '@angular/core/testing';

import { MimeViewerComponent } from './mime-viewer.component';

describe('MimeViewerComponent', () => {
  let component: MimeViewerComponent;
  let fixture: ComponentFixture<MimeViewerComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ MimeViewerComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(MimeViewerComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
