import { Component } from '@angular/core';
import { StatementWorkingBaseComponent } from './statement-working.component';

@Component({
  selector: 'app-cash-flow',
  templateUrl: './statement-working.component.html',
  styleUrls: ['./statement-working.component.css']
})
export class CashFlowComponent extends StatementWorkingBaseComponent {
  readonly statementType = 'cash-flow' as const;
}
