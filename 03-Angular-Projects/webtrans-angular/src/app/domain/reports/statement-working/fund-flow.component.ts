import { Component } from '@angular/core';
import { StatementWorkingBaseComponent } from './statement-working.component';

@Component({
  selector: 'app-fund-flow',
  templateUrl: './statement-working.component.html',
  styleUrls: ['./statement-working.component.css']
})
export class FundFlowComponent extends StatementWorkingBaseComponent {
  readonly statementType = 'fund-flow' as const;
}
