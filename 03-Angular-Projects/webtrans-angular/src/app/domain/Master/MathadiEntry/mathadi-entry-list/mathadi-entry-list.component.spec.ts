import { ComponentFixture, TestBed } from '@angular/core/testing';

import { MathadiEntryListComponent } from './mathadi-entry-list.component';

describe('MathadiEntryListComponent', () => {
  let component: MathadiEntryListComponent;
  let fixture: ComponentFixture<MathadiEntryListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ MathadiEntryListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(MathadiEntryListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
