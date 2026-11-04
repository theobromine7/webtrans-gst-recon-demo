import {Injectable} from '@angular/core';
import {Capacitor,registerPlugin} from '@capacitor/core';
import {Haptics} from '@capacitor/haptics';

const ScanVoice=registerPlugin<{prepare():Promise<void>;scanned():Promise<void>;duplicate():Promise<void>;invalidLr():Promise<void>;stop():Promise<void>;beep():Promise<void>}>('ScanVoice');

@Injectable({providedIn:'root'})
export class ScanFeedbackService {
 voiceError='';
 private active=false;
 private lastError=0;
 private audio?:AudioContext;
 /**
  * Short beep confirming a successful read. Android plays it natively
  * (ToneGenerator in ScanVoicePlugin, media volume); anywhere else, or if the
  * native call fails (e.g. an older APK without the method), Web Audio plays it.
  * Independent of prepare()/stop(), so single scans can use it too.
  */
 beep():void {
  if(Capacitor.getPlatform()==='android'){void ScanVoice.beep().catch(()=>this.webBeep());return;}
  this.webBeep();
 }
 private webBeep():void {
  try{
   const Context=(window as any).AudioContext||(window as any).webkitAudioContext;if(!Context)return;
   const audio=this.audio??=new Context() as AudioContext;void audio.resume?.();
   const tone=audio.createOscillator(),gain=audio.createGain();
   tone.type='square';tone.frequency.value=2600;gain.gain.value=0.12;
   tone.connect(gain).connect(audio.destination);
   tone.start(audio.currentTime);tone.stop(audio.currentTime+0.12);
  }catch{/* no audio output available: the scan itself still succeeds */}
 }
 prepare():void {
  this.active=true;this.lastError=0;
  if(Capacitor.getPlatform()==='android')void ScanVoice.prepare().catch(()=>{this.voiceError='Voice could not start. Check the device text-to-speech engine and media volume.';});
 }
 success():void {
  if(!this.active)return;
  this.beep();
  if(Capacitor.getPlatform()==='android'){void ScanVoice.prepare().then(()=>{if(this.active)return ScanVoice.scanned();return undefined;}).catch(()=>this.fallback('Scanned'));return;}
  if(typeof speechSynthesis!=='undefined'){
   speechSynthesis.cancel();const voice=new SpeechSynthesisUtterance('Scanned');voice.lang='en';voice.rate=1.15;speechSynthesis.speak(voice);
  }
 }
 error(message?:string):void {
  if(!this.active||Date.now()-this.lastError<1200)return;
  this.lastError=Date.now();void Haptics.vibrate({duration:200}).catch(()=>{});
  if(/already scanned/i.test(message||'')){
   if(Capacitor.getPlatform()==='android'){void ScanVoice.prepare().then(()=>{if(this.active)return ScanVoice.duplicate();return undefined;}).catch(()=>this.fallback('Already scanned'));return;}
   if(typeof speechSynthesis!=='undefined'){
    speechSynthesis.cancel();const voice=new SpeechSynthesisUtterance('Already scanned');voice.lang='en';voice.rate=1.15;speechSynthesis.speak(voice);
   }
   return;
  }
  if(this.isInvalidLr(message)){
   if(Capacitor.getPlatform()==='android'){void ScanVoice.prepare().then(()=>{if(this.active)return ScanVoice.invalidLr();return undefined;}).catch(()=>this.fallback('Invalid LR'));return;}
   if(typeof speechSynthesis!=='undefined'){
    speechSynthesis.cancel();const voice=new SpeechSynthesisUtterance('Invalid LR');voice.lang='en';voice.rate=1.15;speechSynthesis.speak(voice);
   }
  }
 }
 private isInvalidLr(message?:string):boolean {
  return /\b(?:lr|cn)\b.*\b(?:not found|not eligible|not in|is invalid)\b|\b(?:not found|not eligible|invalid)\b.*\b(?:lr|cn)\b|does not contain an lr number/i.test(message||'');
 }
 private fallback(text:string):void {
  this.voiceError='Native voice unavailable. Check Android text-to-speech settings and media volume.';
  if(this.active&&typeof speechSynthesis!=='undefined'){speechSynthesis.cancel();const voice=new SpeechSynthesisUtterance(text);voice.lang='en';speechSynthesis.speak(voice);}
 }
 stop():void {
  this.active=false;
  if(Capacitor.getPlatform()==='android')void ScanVoice.stop().catch(()=>{});
  else if(typeof speechSynthesis!=='undefined')speechSynthesis.cancel();
 }
}
