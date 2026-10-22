import { ComponentFixture, TestBed } from '@angular/core/testing';
import { RtochallencomponentComponent } from './rtochallencomponent.component';

describe('RtochallencomponentComponent', () => {
  let component: RtochallencomponentComponent;
  let fixture: ComponentFixture<RtochallencomponentComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [RtochallencomponentComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(RtochallencomponentComponent);
    component = fixture.componentInstance;
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
