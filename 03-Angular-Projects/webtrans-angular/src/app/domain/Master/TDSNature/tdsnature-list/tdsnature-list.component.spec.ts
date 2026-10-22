import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TDSNatureListComponent } from './tdsnature-list.component';

describe('TDSNatureListComponent', () => {
  let component: TDSNatureListComponent;
  let fixture: ComponentFixture<TDSNatureListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TDSNatureListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TDSNatureListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
