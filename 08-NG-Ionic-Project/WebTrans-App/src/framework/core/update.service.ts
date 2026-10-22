// import { Injectable } from '@angular/core';
// import { SwUpdate } from '@angular/service-worker';

// @Injectable({
//   providedIn: 'root'
// })
// export class UpdateService {
//   constructor(private swUpdate: SwUpdate) {
//     console.log('swUpdate.isEnabled',this.swUpdate.isEnabled)
//     if (this.swUpdate.isEnabled) {
//     console.log('swUpdate.isEnabled',this.swUpdate.isEnabled)
//       this.swUpdate.versionUpdates.subscribe(event => {
//         if (event.type === 'VERSION_READY') {
//           const doReload = confirm('New version available. Reload now?');
//           if (doReload) {
//             window.location.reload();
//           }
//         }
//       });
//     }
//   }
// }
