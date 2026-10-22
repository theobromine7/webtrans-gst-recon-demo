// import { Component, Input, OnInit } from '@angular/core';

// @Component({
//   selector: 'app-map',
//   templateUrl: './map.component.html',
//   styleUrls: ['./map.component.css']
// })
// export class MapComponent implements OnInit {
//   @Input() MapData: any[] = [];
//   advancedMarkerOptions: google.maps.marker.AdvancedMarkerElementOptions = {gmpDraggable: false};
//   advancedMarkerPositions: google.maps.LatLngLiteral[] = [];
//   markers: any[] = [];
//   center: google.maps.LatLngLiteral = { lat: 24.1524592, lng: 79.0073682 }; // India
//   zoom = 5;
//   selectedMarker: any = null;

//   constructor() {}

//   ngOnInit(): void {
//     this.MapData = [
//       { lat: 28.7041, long: 77.1025, remark: 'Delhi Origin', status: 'Active', MarkerType: 'origin' },
//       { lat: 19.0760, long: 72.8777, remark: 'Mumbai Destination', status: 'Pending', MarkerType: 'destination' },
//       { lat: 23.0225, long: 72.5714, remark: 'Ahmedabad Vehicle', status: 'In Transit', MarkerType: 'vehicle' }
//     ];

//     if (this.MapData && this.MapData.length > 0) {
//       this.loadMarkers();
//     }
//   }
//   addAdvancedMarker(event: google.maps.MapMouseEvent) {
//     this.advancedMarkerPositions.push(event.latLng.toJSON());
//   }
//   getMarkerIcon(MarkerType: string): string {
//     switch (MarkerType.toLowerCase()) {
//       case 'origin': return 'http://maps.google.com/mapfiles/ms/icons/green-dot.png';
//       case 'destination': return 'http://maps.google.com/mapfiles/ms/icons/red-dot.png';
//       case 'vehicle': return 'http://maps.google.com/mapfiles/ms/icons/blue-dot.png';
//       default: return 'http://maps.google.com/mapfiles/ms/icons/yellow-dot.png';
//     }
//   }

//   loadMarkers(): void {
//     this.markers = this.MapData.map(item => ({
//       position: {
//         lat: item.lat,
//         lng: item.long
//       },
//       label: item.MarkerType.charAt(0).toUpperCase(),
//       info: `${item.remark} (${item.status})`,
//       iconUrl: this.getMarkerIcon(item.MarkerType)
//     }));
//   }

//   onMarkerClick(marker: any): void {
//     this.selectedMarker = marker;
//   }
// }


import { Component, Input, ElementRef, AfterViewInit, OnChanges, SimpleChanges } from '@angular/core';

@Component({
  selector: 'app-map',
  templateUrl: './map.component.html',
  styleUrls: ['./map.component.css']
})
export class MapComponent implements AfterViewInit, OnChanges {
  @Input() lat: number = 0;
  @Input() lng: number = 0;

  constructor(private el: ElementRef) {}

  ngAfterViewInit(): void {
    if (this.lat && this.lng) {
      this.loadMap();
    }
  }

  ngOnChanges(changes: SimpleChanges): void {
    if (changes['lat'] || changes['lng']) {
      this.loadMap();
    }
  }

  loadMap(): void {
    const container = this.el.nativeElement.querySelector('.map-container');
    if (!container) return;

    container.innerHTML = ''; // Clear old map
    const iframe = document.createElement('iframe');
    iframe.width = '100%';
    iframe.height = '100%';
    iframe.style.border = '0';
    iframe.setAttribute('loading', 'lazy');
    iframe.allowFullscreen = true;
    iframe.referrerPolicy = 'no-referrer-when-downgrade';

    // ✅ Embed Google Map at the given coordinates
    iframe.src = `https://www.google.com/maps?q=${this.lat},${this.lng}&z=14&output=embed`;

    container.appendChild(iframe);
  }
}
