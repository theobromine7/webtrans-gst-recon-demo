import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PartydivisorviewlistComponent } from './partydivisorviewlist.component';

describe('PartydivisorviewlistComponent', () => {
  let component: PartydivisorviewlistComponent;
  let fixture: ComponentFixture<PartydivisorviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PartydivisorviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PartydivisorviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
