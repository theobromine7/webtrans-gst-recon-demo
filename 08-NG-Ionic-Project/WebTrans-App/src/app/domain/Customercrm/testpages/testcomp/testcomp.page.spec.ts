import { ComponentFixture, TestBed } from '@angular/core/testing';
import { TestcompPage } from './testcomp.page';

describe('TestcompPage', () => {
  let component: TestcompPage;
  let fixture: ComponentFixture<TestcompPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(TestcompPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
