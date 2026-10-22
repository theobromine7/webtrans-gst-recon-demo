import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FtllhsviewlistComponent } from './ftllhsviewlist.component';

describe('FtllhsviewlistComponent', () => {
  let component: FtllhsviewlistComponent;
  let fixture: ComponentFixture<FtllhsviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FtllhsviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FtllhsviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
