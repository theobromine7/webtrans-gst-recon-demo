import { ComponentFixture, TestBed } from '@angular/core/testing';

import { MathadiEntryComponent } from './mathadi-entry.component';

describe('MathadiEntryComponent', () => {
  let component: MathadiEntryComponent;
  let fixture: ComponentFixture<MathadiEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ MathadiEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(MathadiEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
