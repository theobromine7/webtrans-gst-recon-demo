import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CsapprovalscreenComponent } from './csapprovalscreen.component';

describe('CsapprovalscreenComponent', () => {
  let component: CsapprovalscreenComponent;
  let fixture: ComponentFixture<CsapprovalscreenComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CsapprovalscreenComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CsapprovalscreenComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
