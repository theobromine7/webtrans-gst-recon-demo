import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReasonmasterviewlistComponent } from './reasonmasterviewlist.component';

describe('ReasonmasterviewlistComponent', () => {
  let component: ReasonmasterviewlistComponent;
  let fixture: ComponentFixture<ReasonmasterviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReasonmasterviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReasonmasterviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
