import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PartyuploadComponent } from './partyupload.component';

describe('PartyuploadComponent', () => {
  let component: PartyuploadComponent;
  let fixture: ComponentFixture<PartyuploadComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PartyuploadComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PartyuploadComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
