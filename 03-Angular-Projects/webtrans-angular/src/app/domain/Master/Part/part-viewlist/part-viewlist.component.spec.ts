import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PartViewlistComponent } from './part-viewlist.component';

describe('PartViewlistComponent', () => {
  let component: PartViewlistComponent;
  let fixture: ComponentFixture<PartViewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PartViewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PartViewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
