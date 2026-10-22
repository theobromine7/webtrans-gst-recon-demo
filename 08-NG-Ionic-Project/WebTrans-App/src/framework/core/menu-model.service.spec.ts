import { TestBed } from '@angular/core/testing';
import { MenuModelService } from './menu-model.service';

const entry = (headId: number, head: string, names: string, descs: string, pos: string) =>
  ({ NavManuHead: headId, ParentComponentName: head, ComponentNames: names, ComponentDescriptions: descs, position: pos });
const login = (list: any[]) => localStorage.setItem('LegacySessionData', JSON.stringify({ CustomData: { ComponentList: JSON.stringify(list) } }));

describe('MenuModelService', () => {
  let menu: MenuModelService;
  beforeEach(() => { localStorage.clear(); menu = TestBed.inject(MenuModelService); });
  afterEach(() => localStorage.clear());

  it('groups by head (without the "Mobile " prefix), labels from the description, entry pages left out', () => {
    login([
      entry(2000, 'Mobile Operations', 'LhslistPage,LhsentryPage,LhsApprovalListPage', 'LHS,LHS Entry,Approve LHS', '9,10,11'),
      entry(1999, 'Mobile Booking', 'CnentryPage,CnlistPage', 'CN Entry,Consignment', '2,1'),
    ]);
    const groups = menu.buildGroups();
    expect(groups.map(g => g.label)).toEqual(['Booking', 'Operations']);               // by head id
    expect(groups[0].items.map(i => i.label)).toEqual(['Consignment']);                 // description, entry page excluded
    expect(groups[1].items.map(i => i.label)).toEqual(['LHS', 'Approve LHS']);
    expect(groups[1].items[1].route).toBe('/domain/lhs-approval-list');
    expect(groups[0].items[0].relatedRoutes).toEqual(['/domain/CNEntry']);
  });

  it('orders by position, zero / empty last', () => {
    login([entry(1, 'Mobile Delivery', 'PoduploadPage,DrslistPage,DeliveryentryviewlistPage', 'POD,DRS,Delivery', '0,5,2')]);
    expect(menu.buildGroups()[0].items.map(i => i.label)).toEqual(['Delivery', 'DRS', 'POD']);
  });

  it('ignores web components and heads with nothing to show; empty list gives no groups', () => {
    login([entry(1, 'Masters', 'PartylistComponent', 'Party', '1'), entry(2, 'Mobile Tools', 'LrprintPage', 'LR Print', '1')]);
    expect(menu.buildGroups().map(g => g.label)).toEqual(['Tools']);
    login([]);
    expect(menu.buildGroups()).toEqual([]);
  });

  it('falls back to the route title when the description is missing, and keeps one array until the session changes', () => {
    login([entry(1, 'Mobile Masters', 'VehiclePage', '', '1')]);
    const first = menu.buildGroups();
    expect(first[0].items[0].label).toBe('Vehicle');
    expect(menu.buildGroups()).toBe(first);
    login([entry(1, 'Mobile Masters', 'VehiclePage', 'Trucks', '1')]);
    expect(menu.buildGroups()[0].items[0].label).toBe('Trucks');
  });

  it('every SideBar route in the app has a menu icon and resolves from its component name', () => {
    login([entry(1, 'Mobile All', 'CnlistPage,ShortGCListPage,IndentListPage,LARviewlistPage,GdmviewlistPage,LhslistPage,LhsApprovalListPage,DeliveryentryviewlistPage,DrslistPage,PoduploadPage,SettlementlistPage,PartyPage,VehiclePage,ParkdispatchPage,LrprintPage', '', '')]);
    const items = menu.buildGroups()[0].items;
    expect(items.length).toBe(15);
    items.forEach(i => expect(i.icon).withContext(i.component).not.toBe(''));
  });
});
