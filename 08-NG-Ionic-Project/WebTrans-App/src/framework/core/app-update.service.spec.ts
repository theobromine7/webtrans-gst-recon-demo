import { UpdateCheckResponse, decideUpdate, rememberedBlock } from './app-update.service';

const res = (over: Partial<UpdateCheckResponse>): UpdateCheckResponse => ({
  status: 'none', currentVersionCode: 3, latestVersionCode: 5, latestVersionName: '2.1.0',
  minRequiredVersionCode: 4, minRequiredVersionName: '2.0.0', releaseNotes: 'notes', storeUrl: null, ...over,
});

describe('decideUpdate', () => {
  it('blocks on a mandatory (MAJOR) update and names the required version', () => {
    const d = decideUpdate(res({ status: 'mandatory' }), null);
    expect(d.required).toEqual({ minVersionCode: 4, versionName: '2.0.0', notes: 'notes' });
    expect(d.offer).toBeNull();
  });

  it('a mandatory update is never skippable, even if that version was skipped as a minor before', () => {
    expect(decideUpdate(res({ status: 'mandatory' }), 4).required).not.toBeNull();
  });

  it('offers an optional (MINOR) update once; a skipped version is not offered again', () => {
    expect(decideUpdate(res({ status: 'optional' }), null).offer).toEqual({ versionCode: 5, versionName: '2.1.0', notes: 'notes' });
    expect(decideUpdate(res({ status: 'optional' }), 5).offer).toBeNull();
    expect(decideUpdate(res({ status: 'optional' }), 4).offer).not.toBeNull(); // skipped an older minor only
  });

  it('up to date unblocks and offers nothing', () => {
    expect(decideUpdate(res({ status: 'none' }), null)).toEqual({ required: null, offer: null });
  });
});

describe('rememberedBlock', () => {
  const saved = { minVersionCode: 4, versionName: '2.0.0', notes: '' };
  it('keeps blocking offline while the installed build is below the remembered MAJOR', () => {
    expect(rememberedBlock(saved, 3)).toBe(saved);
  });
  it('is dropped once the update is installed', () => {
    expect(rememberedBlock(saved, 4)).toBeNull();
    expect(rememberedBlock(null, 1)).toBeNull();
  });
});
