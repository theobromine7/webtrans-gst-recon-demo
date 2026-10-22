import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LAREntryComponent } from './larentry.component';

describe('LAREntryComponent', () => {
  let component: LAREntryComponent;
  let fixture: ComponentFixture<LAREntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LAREntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LAREntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
