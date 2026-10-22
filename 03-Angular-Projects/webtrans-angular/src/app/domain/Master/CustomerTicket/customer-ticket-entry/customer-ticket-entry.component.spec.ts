import { ComponentFixture, TestBed } from '@angular/core/testing';
import { NO_ERRORS_SCHEMA } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterTestingModule } from '@angular/router/testing';

import { CustomerTicketEntryComponent } from './customer-ticket-entry.component';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

describe('CustomerTicketEntryComponent', () => {
  let component: CustomerTicketEntryComponent;
  let fixture: ComponentFixture<CustomerTicketEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [CustomerTicketEntryComponent],
      imports: [FormsModule, RouterTestingModule],
      providers: [
        { provide: RestApiService, useValue: { getPostApiResponse: () => undefined } },
        {
          provide: RafaiOrmWrapper,
          useValue: {
            isDataRecordMarkedAsCreate: () => false,
            formatDisplayDate: (value: any) => value,
            formatInputDateTime: (value: any) => value,
            markDataRecordAsUpdated: jasmine.createSpy('markDataRecordAsUpdated'),
            isDataRecordMarkedAsDeleted: () => false,
            markOrDeleteDataRecord: jasmine.createSpy('markOrDeleteDataRecord')
          }
        },
        {
          provide: ComboDialogService,
          useValue: {
            subscribeComboDialogs: () => undefined,
            openInfoDialog: () => ({ afterClosed: () => ({ subscribe: () => undefined }) })
          }
        },
        {
          provide: LocalStorageService,
          useValue: { getSessionData: () => ({ LoginUser: { Code: '1', Text: 'User' }, LoginBranch: { Code: '1', Text: 'Branch' } }) }
        }
      ],
      schemas: [NO_ERRORS_SCHEMA]
    }).compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CustomerTicketEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  it('keeps an edited comment textarea at a comfortable minimum height', () => {
    const textarea = document.createElement('textarea');
    Object.defineProperty(textarea, 'scrollHeight', { configurable: true, value: 90 });

    component.resizeCommentTextarea(textarea);

    expect(textarea.style.height).toBe('180px');
    expect(textarea.style.overflowY).toBe('hidden');
  });

  it('caps long comment editors and enables vertical scrolling', () => {
    const textarea = document.createElement('textarea');
    Object.defineProperty(textarea, 'scrollHeight', { configurable: true, value: 1200 });

    component.resizeCommentTextarea(textarea);

    expect(textarea.style.height).toBe('480px');
    expect(textarea.style.overflowY).toBe('auto');
  });

  it('loads comment into Comment Box and activates edit mode on editComment', () => {
    const testComment = {
      RowId: 101,
      CommentText: 'Existing comment text',
      CreatedBy: { Code: '1', Text: 'User' }
    };
    component.ticketComments = [testComment];

    component.editComment(testComment);

    expect(component.isCommentEditMode).toBeTrue();
    expect(component.selectedCommentRowId).toBe(101);
    expect(component.newCommentText).toBe('Existing comment text');
  });

  it('updates comment text, marks record updated and resets edit mode on updateComment', () => {
    const testComment = {
      RowId: 101,
      CommentText: 'Initial text',
      CreatedBy: { Code: '1', Text: 'User' }
    };
    component.ticketComments = [testComment];
    component.isCommentEditMode = true;
    component.selectedCommentRowId = 101;
    component.newCommentText = 'Updated comment text';

    component.updateComment();

    expect(testComment.CommentText).toBe('Updated comment text');
    expect(component.oRafaiOrmWrapper.markDataRecordAsUpdated).toHaveBeenCalledWith(testComment);
    expect(component.isCommentEditMode).toBeFalse();
    expect(component.selectedCommentRowId).toBeNull();
    expect(component.newCommentText).toBe('');
  });

  it('resets edit mode and leaves original comment unchanged on cancelCommentEdit', () => {
    const testComment = {
      RowId: 101,
      CommentText: 'Original text',
      CreatedBy: { Code: '1', Text: 'User' }
    };
    component.ticketComments = [testComment];
    component.isCommentEditMode = true;
    component.selectedCommentRowId = 101;
    component.newCommentText = 'Draft modified text';

    component.cancelCommentEdit();

    expect(testComment.CommentText).toBe('Original text');
    expect(component.isCommentEditMode).toBeFalse();
    expect(component.selectedCommentRowId).toBeNull();
    expect(component.newCommentText).toBe('');
  });

  it('correctly loads newly selected comment when switching comments while in edit mode', () => {
    const comment1 = { RowId: 101, CommentText: 'Comment 1', CreatedBy: { Code: '1', Text: 'User' } };
    const comment2 = { RowId: 102, CommentText: 'Comment 2', CreatedBy: { Code: '1', Text: 'User' } };
    component.ticketComments = [comment1, comment2];

    component.editComment(comment1);
    expect(component.selectedCommentRowId).toBe(101);
    expect(component.newCommentText).toBe('Comment 1');

    component.editComment(comment2);
    expect(component.selectedCommentRowId).toBe(102);
    expect(component.newCommentText).toBe('Comment 2');
    expect(comment1.CommentText).toBe('Comment 1');
  });
});
