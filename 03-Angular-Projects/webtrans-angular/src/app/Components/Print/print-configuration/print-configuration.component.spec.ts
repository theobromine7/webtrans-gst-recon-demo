import { PrintConfigurationComponent } from './print-configuration.component';
import { PrintEngineService } from '../print-engine.service';

describe('print configuration document import', () => {
  let component: PrintConfigurationComponent;
  const image = { naturalWidth: 1684, naturalHeight: 1190 } as HTMLImageElement;

  beforeEach(() => {
    component = new PrintConfigurationComponent({} as PrintEngineService);
    spyOn(component as any, 'buildRuleElements').and.returnValue('');
  });

  it('positions separate OCR words using the original landscape page dimensions', () => {
    component.importStructureOnly = false;
    const data = { blocks: [{ paragraphs: [{ lines: [{
      text: 'Title Value', confidence: 90, bbox: { x0: 80, y0: 100, x1: 450, y1: 120 },
      words: [
        { text: 'Title', confidence: 90, bbox: { x0: 80, y0: 100, x1: 140, y1: 120 } },
        { text: 'Value', confidence: 90, bbox: { x0: 400, y0: 100, x1: 450, y1: 120 } }
      ]
    }] }] }] };
    const html = component['buildOcrPage'](image, data, 1, 297, 210);
    const doc = new DOMParser().parseFromString(html, 'text/html');
    const words = doc.querySelectorAll<HTMLElement>('.ocr-text');
    expect(words.length).toBe(2);
    expect(words[0].textContent).toBe('Title');
    expect(words[1].style.left).toBe('23.753%');
    expect(parseFloat(words[0].style.fontSize)).toBeCloseTo(15.3, 1);
    expect(doc.querySelector('style')?.textContent).toContain('size: 297.00mm 210.00mm');
    expect((doc.querySelector('.ocr-page') as HTMLElement).style.getPropertyValue('page')).toBe('imported-page-1');
  });

  it('detects multiple short table rules on the same scan line', async () => {
    const canvas = document.createElement('canvas');
    canvas.width = 1000;
    canvas.height = 500;
    const context = canvas.getContext('2d')!;
    context.fillStyle = '#fff';
    context.fillRect(0, 0, canvas.width, canvas.height);
    context.fillStyle = '#000';
    context.fillRect(100, 100, 100, 4);
    context.fillRect(400, 100, 100, 4);
    const scan = new Image();
    scan.src = canvas.toDataURL();
    await scan.decode();
    const rules = component['detectDocumentRules'](scan);
    expect(rules.filter(rule => rule.width > 5 && rule.height < 1).length).toBe(2);
  });

  it('replaces selected imported text with a mapped field without moving its box', () => {
    const element = document.createElement('div');
    element.className = 'ocr-text';
    element.style.left = '25%';
    element.textContent = 'Sample';
    component.selectedElement = element;
    spyOn(component, 'syncFromDesigner');
    expect(component['replaceSelectedMappingSlot']('<span>{{A.field}}</span>')).toBeTrue();
    expect(element.style.left).toBe('25%');
    expect(element.textContent).toBe('{{A.field}}');
  });
});
