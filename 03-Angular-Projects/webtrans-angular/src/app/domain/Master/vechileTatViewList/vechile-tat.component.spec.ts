import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VechileTatComponent } from './vechile-tat.component';

describe('VechileTatComponent', () => {
  let component: VechileTatComponent;
  let fixture: ComponentFixture<VechileTatComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ VechileTatComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(VechileTatComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
