import { ComponentFixture, TestBed } from '@angular/core/testing';

import { MimeViewOtherimgComponent } from './mime-view-otherimg.component';

describe('MimeViewOtherimgComponent', () => {
  let component: MimeViewOtherimgComponent;
  let fixture: ComponentFixture<MimeViewOtherimgComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ MimeViewOtherimgComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(MimeViewOtherimgComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
