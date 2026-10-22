import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FtllhsentryComponent } from './ftllhsentry.component';

describe('FtllhsentryComponent', () => {
  let component: FtllhsentryComponent;
  let fixture: ComponentFixture<FtllhsentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FtllhsentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FtllhsentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
