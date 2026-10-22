import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TripreportComponent } from './tripreport.component';

describe('TripreportComponent', () => {
  let component: TripreportComponent;
  let fixture: ComponentFixture<TripreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TripreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TripreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
