import { HomeDashboardData } from './home-dashboard.service';
export const HOME_VISUAL_SCENARIOS:string[]=[];
export function homeVisualLabels(_scenario:string,rows:{name:string;value:number}[]){return rows;}
export function homeVisualFixture(_scenario:string,real:HomeDashboardData):HomeDashboardData { return real; }
