import { ComponentFixture, TestBed } from '@angular/core/testing';

import { StockuploadComponent } from './stockupload.component';

describe('StockuploadComponent', () => {
  let component: StockuploadComponent;
  let fixture: ComponentFixture<StockuploadComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ StockuploadComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(StockuploadComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
