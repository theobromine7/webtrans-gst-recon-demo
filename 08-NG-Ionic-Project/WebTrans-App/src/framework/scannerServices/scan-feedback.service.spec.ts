import { ScanFeedbackService } from './scan-feedback.service';

describe('ScanFeedbackService.beep (web fallback)', () => {
  it('plays a short tone through Web Audio when not on Android', () => {
    const started: number[] = [];
    const fakeOscillator = {
      type: '', frequency: { value: 0 },
      connect: (node: any) => node,
      start: (t: number) => started.push(t),
      stop: jasmine.createSpy('stop'),
    };
    const fakeGain = { gain: { value: 0 }, connect: (node: any) => node };
    const FakeContext = jasmine.createSpy('AudioContext').and.callFake(function (this: any) {
      this.currentTime = 1;
      this.destination = {};
      this.resume = () => Promise.resolve();
      this.createOscillator = () => fakeOscillator;
      this.createGain = () => fakeGain;
    });
    const original = (window as any).AudioContext;
    (window as any).AudioContext = FakeContext;
    try {
      const feedback = new ScanFeedbackService();
      feedback.beep();
      feedback.beep();
      expect(FakeContext).toHaveBeenCalledTimes(1); // one context reused
      expect(started).toEqual([1, 1]);
      expect(fakeOscillator.stop).toHaveBeenCalledWith(1.12);
    } finally {
      (window as any).AudioContext = original;
    }
  });

  it('never throws when audio is unavailable', () => {
    const original = (window as any).AudioContext;
    (window as any).AudioContext = undefined;
    try {
      expect(() => new ScanFeedbackService().beep()).not.toThrow();
    } finally {
      (window as any).AudioContext = original;
    }
  });
});
