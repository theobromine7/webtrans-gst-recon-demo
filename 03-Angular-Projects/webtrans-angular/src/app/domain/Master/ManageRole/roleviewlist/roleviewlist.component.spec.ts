import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RoleviewlistComponent } from './roleviewlist.component';

describe('RoleviewlistComponent', () => {
  let component: RoleviewlistComponent;
  let fixture: ComponentFixture<RoleviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RoleviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RoleviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
