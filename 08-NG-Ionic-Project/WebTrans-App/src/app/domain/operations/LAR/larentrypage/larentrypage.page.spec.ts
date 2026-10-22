import { ComponentFixture, TestBed } from '@angular/core/testing';
import { LARentrypagePage } from './larentrypage.page';

describe('LARentrypagePage', () => {
  let component: LARentrypagePage;
  let fixture: ComponentFixture<LARentrypagePage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(LARentrypagePage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
