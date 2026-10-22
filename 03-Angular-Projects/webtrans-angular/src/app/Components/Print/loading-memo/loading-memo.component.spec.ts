import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LoadingMemoComponent } from './loading-memo.component';

describe('LoadingMemoComponent', () => {
  let component: LoadingMemoComponent;
  let fixture: ComponentFixture<LoadingMemoComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LoadingMemoComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LoadingMemoComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
