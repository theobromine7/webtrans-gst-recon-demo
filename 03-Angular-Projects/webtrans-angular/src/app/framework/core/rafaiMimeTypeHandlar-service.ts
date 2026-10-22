import { Injectable } from '@angular/core';
import * as XLSX from 'xlsx';
import { saveAs } from 'file-saver';
import * as JSZip from 'jszip';
import { RestApiService } from './restapi.service';

@Injectable({
  providedIn: 'root'
})
export class RafaiMimetypeHandlar {
  constructor(
    public oRestApiService: RestApiService,
  ) { }

  // Getting media types 
  public getMimeType(extensionOrMime: string): string {
    if (!extensionOrMime) return 'application/octet-stream';

    const cleaned = extensionOrMime.trim().toLowerCase().replace(/^\./, '');

    // If input is already a MIME type
    if (cleaned.includes('/')) return cleaned;

    switch (cleaned) {
      // PDF
      case 'pdf': return 'application/pdf';

      // Images
      case 'jpeg':
      case 'jpg':
      case 'jfif':
      case 'pjpeg':
      case 'pjp': return 'image/jpeg';
      case 'png': return 'image/png';
      case 'gif': return 'image/gif';
      case 'bmp': return 'image/bmp';
      case 'webp': return 'image/webp';
      case 'svg': return 'image/svg+xml';
      case 'ico':
      case 'cur': return 'image/x-icon';
      case 'tif':
      case 'tiff': return 'image/tiff';

      // Office Documents
      // case 'doc': return 'application/msword';
      // case 'docx': return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      // case 'xls': return 'application/vnd.ms-excel';
      // case 'xlsx': return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      // case 'ppt': return 'application/vnd.ms-powerpoint';
      // case 'pptx': return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';

      // Text & CSV
      // case 'txt': return 'text/plain';
      // case 'csv': return 'text/csv';

      // Compressed
      // case 'zip': return 'application/zip';
      // case 'rar': return 'application/vnd.rar';
      // case '7z': return 'application/x-7z-compressed';

      default: return 'application/octet-stream';
    }
  }
  ///

  /**
   * Reads an Excel file (.xlsx, .xls, .csv) and converts it into a stringified key-value pair JSON
   */
  public readExcelFile(event: any): Promise<string> {
    return new Promise((resolve, reject) => {
      const file = event.target.files[0];
      if (!file) {
        reject('No file selected');
        return;
      }

      const reader = new FileReader();
      const fileExtension = file.name.split('.').pop()?.toLowerCase();

      reader.onload = (e: any) => {
        try {
          let jsonData: any[] = [];

          const data = new Uint8Array(e.target.result);
          const workbook = XLSX.read(data, { type: 'array' });
          const sheetName = workbook.SheetNames[0];
          const worksheet = workbook.Sheets[sheetName];
          const range = XLSX.utils.decode_range(worksheet['!ref'] || '');
          const headers: string[] = [];
          const dateColumnIndexes: number[] = [];

          for (let C = range.s.c; C <= range.e.c; ++C) {
            const headerCell = worksheet[XLSX.utils.encode_cell({ c: C, r: range.s.r })];
            const header = headerCell ? String(headerCell.v).trim() : `Column${C}`;
            headers.push(header);

            // Check if header contains 'date' (case-insensitive)
            if (/date/i.test(header)) {
              dateColumnIndexes.push(C);
            }
          }

          for (let R = range.s.r + 1; R <= range.e.r; ++R) {
            const row: any = {};
            let isEmptyRow = true;

            for (let C = range.s.c; C <= range.e.c; ++C) {
              const cellRef = XLSX.utils.encode_cell({ c: C, r: R });
              const cell = worksheet[cellRef];
              const header = headers[C - range.s.c];

              if (!cell) {
                row[header] = '';
                continue;
              }

              let value = cell.v;

              // Apply date formatting only for recognized 'date' columns
              if (dateColumnIndexes.includes(C)) {
                const parsed = XLSX.SSF.parse_date_code(cell.v);
                if (parsed && parsed.y > 1900) {
                  const yyyy = parsed.y;
                  const mm = String(parsed.m).padStart(2, '0');
                  const dd = String(parsed.d).padStart(2, '0');
                  const hh = String(parsed.H || 0).padStart(2, '0');
                  const min = String(parsed.M || 0).padStart(2, '0');
                  const ss = String(Math.floor(parsed.S || 0)).padStart(2, '0');
                  value = `${yyyy}-${mm}-${dd}T${hh}:${min}:${ss}`;

                }
              }

              if (value !== '') isEmptyRow = false;
              row[header] = value;
            }

            if (!isEmptyRow) {
              jsonData.push(row);
            }
          }

          resolve(JSON.stringify(jsonData));
        } catch (error) {
          reject('Error reading file: ' + (error as any).message);
        }
      };

      reader.onerror = () => reject('File reading error');

      reader.readAsArrayBuffer(file);
    });
  }

  /**
   * Exports JSON data to a CSV file
   */
  // public exportToCSV(jsonData: any[], fileName: string = 'data.csv') {
  //   const formattedData = jsonData.map(row => {
  //     const formattedRow: { [key: string]: any } = {};
  //     Object.entries(row).forEach(([key, value]) => {
  //       if (
  //         typeof value === 'string' &&
  //         /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2})?/.test(value)
  //       ) {
  //         const dateObj = new Date(value);

  //         // Check for default/placeholder dates
  //         const isDefaultDate =
  //           dateObj.getFullYear() <= 1901 || value.startsWith('1900') || value.startsWith('0001');

  //         if (isDefaultDate || isNaN(dateObj.getTime())) {
  //           formattedRow[key] = ''; // Replace with blank if invalid or default date
  //         } else {
  //           const yyyy = dateObj.getFullYear();
  //           const mm = String(dateObj.getMonth() + 1).padStart(2, '0');
  //           const dd = String(dateObj.getDate()).padStart(2, '0');
  //           const hh = String(dateObj.getHours()).padStart(2, '0');
  //           const min = String(dateObj.getMinutes()).padStart(2, '0');
  //           const ss = String(dateObj.getSeconds()).padStart(2, '0');
  //           formattedRow[key] = `${yyyy}-${mm}-${dd} ${hh}:${min}:${ss}`;
  //         }
  //       } else {
  //         formattedRow[key] = value;
  //       }
  //     });
  //     return formattedRow;
  //   });

  //   const worksheet = XLSX.utils.json_to_sheet(formattedData);
  //   const csvData = XLSX.utils.sheet_to_csv(worksheet);

  //   const blob = new Blob([csvData], { type: 'text/csv;charset=utf-8;' });
  //   saveAs(blob, fileName);
  // }

  public exportToCSV(jsonData: any[], fileName: string = 'data.csv') {
    const formattedData: any[] = [];
    const chunkSize = 1000;
    let index = 0;

    const processChunk = () => {
      const end = Math.min(index + chunkSize, jsonData.length);
      for (; index < end; index++) {
        const row = jsonData[index];
        const formattedRow: { [key: string]: any } = {};

        Object.entries(row).forEach(([key, value]) => {
          if (
            typeof value === 'string' &&
            /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2})?/.test(value)
          ) {
            const dateObj = new Date(value);
            const isDefaultDate =
              dateObj.getFullYear() <= 1901 ||
              value.startsWith('1900') ||
              value.startsWith('0001');

            if (isDefaultDate || isNaN(dateObj.getTime())) {
              formattedRow[key] = '';
            } else {
              const yyyy = dateObj.getFullYear();
              const mm = String(dateObj.getMonth() + 1).padStart(2, '0');
              const dd = String(dateObj.getDate()).padStart(2, '0');
              const hh = String(dateObj.getHours()).padStart(2, '0');
              const min = String(dateObj.getMinutes()).padStart(2, '0');
              const ss = String(dateObj.getSeconds()).padStart(2, '0');
              formattedRow[key] = `${yyyy}-${mm}-${dd} ${hh}:${min}:${ss}`;
            }
          } else {
            formattedRow[key] = value;
          }
        });

        formattedData.push(formattedRow);
      }

      if (index < jsonData.length) {
        setTimeout(processChunk, 0); // yield to browser
      } else {
        const worksheet = XLSX.utils.json_to_sheet(formattedData);
        const csvData = XLSX.utils.sheet_to_csv(worksheet);
        const blob = new Blob([csvData], { type: 'text/csv;charset=utf-8;' });
        saveAs(blob, fileName);
      }
    };

    processChunk();
  }

  //// pod Upload 
  public async uploadPods(files: File[], docNo: string): Promise<{ success: boolean, message: string }> {
    if (!files || !files.length) {
      return { success: false, message: "No files selected" };
    }

    const processedFiles = await Promise.all(
      files.map(async (file) => {
        const base64String = await this.convertFileToBase64(file);
        return {
          FName: file.name,
          FileType: file.type.split('/')[1],
          DOC: docNo || 'BULK_UPLOAD',
          Bytes: base64String
        };
      })
    );

    const oDataInPackets = {
      DOC: docNo || 'BULK_UPLOAD',
      Files: JSON.stringify(processedFiles)
    };

    const sContext = "uploadPOD";

    return new Promise((resolve) => {
      this.oRestApiService.getPostApiResponse(
        "LGT_TOOLS",
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            resolve({
              success: false,
              message: oApiResponse.ErrorMsg || "Upload failed"
            });
          } else {
            resolve({
              success: true,
              message: oApiResponse.ErrorMsg || "Files uploaded successfully"
            });
          }
        }
      );
    });
  }
  public async uploadimg(files: File[], docNo: string): Promise<{ success: boolean, message: string }> {
    if (!files || !files.length) {
      return { success: false, message: "No files selected" };
    }

    const processedFiles = await Promise.all(
      files.map(async (file) => {
        const base64String = await this.convertFileToBase64(file);
        return {
          FName: file.name,
          FileType: file.type.split('/')[1],
          DOC: docNo || 'BULK_UPLOAD',
          Bytes: base64String
        };
      })
    );

    const oDataInPackets = {
      DOC: docNo || 'BULK_UPLOAD',
      Files: JSON.stringify(processedFiles)
    };

    const sContext = "UploadOTHER";

    return new Promise((resolve) => {
      this.oRestApiService.getPostApiResponse(
        "LGT_TOOLS",
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            resolve({
              success: false,
              message: oApiResponse.ErrorMsg || "Upload failed"
            });
          } else {
            resolve({
              success: true,
              message: oApiResponse.ErrorMsg || "Files uploaded successfully"
            });
          }
        }
      );
    });
  }

  // to get all files against specific LR
  public GetPods(docNumber: string): Promise<{ success: boolean, files?: any[], errorMsg?: string }> {
    const oDataInPackets = { DOC: docNumber };
    const sContext = "GetuploadPOD";

    return new Promise((resolve) => {
      this.oRestApiService.getPostApiResponse(
        "LGT_TOOLS",
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            // return error message
            resolve({ success: false, errorMsg: oApiResponse.ErrorMsg });
          } else {
            const files = JSON.parse(oApiResponse.DataOutPackets.Files || '[]');
            resolve({ success: true, files });
          }
        }
      );
    });
  }
  public Getimg(docNumber: string): Promise<{ success: boolean, files?: any[], errorMsg?: string }> {
    const oDataInPackets = { DOC: docNumber };
    const sContext = "GetUploadOTHER";

    return new Promise((resolve) => {
      this.oRestApiService.getPostApiResponse(
        "LGT_TOOLS",
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            // return error message
            resolve({ success: false, errorMsg: oApiResponse.ErrorMsg });
          } else {
            const files = JSON.parse(oApiResponse.DataOutPackets.Files || '[]');
            resolve({ success: true, files });
          }
        }
      );
    });
  }
 
  // delete 
  public async deletePod(docNo: string, fileName: string): Promise<{ success: boolean, message: string }> {
    return new Promise((resolve) => {
      const oDataInPackets = {
        FName: fileName,
        DOC: docNo
      };

      const sContext = "DeletePOD";

      this.oRestApiService.getPostApiResponse(
        "LGT_TOOLS",
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            resolve({
              success: false,
              message: oApiResponse.ErrorMsg || oApiResponse.DataOutPackets?.["StatusMsg"] || "Delete failed"
            });
          } else {
            resolve({
              success: true,
              message: oApiResponse.ErrorMsg || "File deleted successfully"
            });
          }
        }
      );
    });
  }
  public async deleteimg(docNo: string, fileName: string): Promise<{ success: boolean, message: string }> {
    return new Promise((resolve) => {
      const oDataInPackets = {
        FName: fileName,
        DOC: docNo
      };

      const sContext = "DeleteUploadOTHER";

      this.oRestApiService.getPostApiResponse(
        "LGT_TOOLS",
        sContext,
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            resolve({
              success: false,
              message: oApiResponse.ErrorMsg || oApiResponse.DataOutPackets?.["StatusMsg"] || "Delete failed"
            });
          } else {
            resolve({
              success: true,
              message: oApiResponse.ErrorMsg || "File deleted successfully"
            });
          }
        }
      );
    });
  }
  /**
    * Create and download a ZIP file for given files.
    * @param docNosString Comma-separated LR No's (e.g. "LR001,LR002")
    * @param fetchFilesFn Function that takes a docNo and returns Promise<{ success: boolean, files?: any[], errorMsg?: string }>
    * Each file should be { FName: string, FileType: string, Bytes: base64string }
    */
  public async downloadDocsAsZip(
    docNosString: string,
    fetchFilesFn: (docNo: string) => Promise<{ success: boolean, files?: any[], errorMsg?: string }>, zipFileName: string = 'Documents.zip'): Promise<void> {
    if (!docNosString) {
      alert("No LR numbers found");
      return;
    }

    const docNos = docNosString.split(',').map(x => x.trim()).filter(x => x);
    if (!docNos.length) {
      alert("Invalid LR numbers");
      return;
    }

    const zip = new JSZip();
    let filesAdded = 0;

    for (const docNo of docNos) {
      try {
        const result = await fetchFilesFn(docNo);

        if (!result.success) {
          console.error(`Error fetching files for ${docNo}:`, result.errorMsg);
          // ManageMsgPanel.showScreenMessage(MsgType.Error, result.errorMsg || `Error fetching files for ${docNo}`, 'head');
          continue;
        }

        if (result.files && result.files.length) {
          for (const file of result.files) {
            const byteCharacters = atob(file.Bytes.replace(/\s/g, '')); // cleanup base64
            const byteNumbers = new Array(byteCharacters.length);
            for (let i = 0; i < byteCharacters.length; i++) {
              byteNumbers[i] = byteCharacters.charCodeAt(i);
            }
            const byteArray = new Uint8Array(byteNumbers);

            const fileName = file.FName || `${docNo}.${this.getMimeType(file.FileType)}`;
            zip.file(`${docNo}/${fileName}`, byteArray); // group under LR folder
            filesAdded++;
          }
        }
      } catch (err) {
        console.error(`Unexpected error fetching files for ${docNo}:`, err);
        //ManageMsgPanel.showScreenMessage(MsgType.Error, `Unexpected error fetching files for ${docNo}`, 'head');
      }
    }

    if (filesAdded === 0) {
      const displayName = zipFileName.replace(/\.zip$/i, "");
      alert(`No PODs found for the Lr's in Invoice ${displayName}`);
      return;
    }

    const content = await zip.generateAsync({ type: 'blob' });
    saveAs(content, zipFileName);
  }

  // for downloading files in project  root . pass the path to function
  public DownloadTemplatefile(path: string, fileName: string) {
    const filePath = path;
    const link = document.createElement('a');
    link.href = filePath;
    link.download = fileName;
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  }

  // common use 
  public convertFileToBase64(file: File): Promise<string> {
    return new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.readAsDataURL(file);
      reader.onload = () => resolve((reader.result as string).split(',')[1]);
      reader.onerror = (error) => reject(error);
    });
  }

}

