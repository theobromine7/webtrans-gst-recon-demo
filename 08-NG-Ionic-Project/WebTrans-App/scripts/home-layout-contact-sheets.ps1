param([Parameter(Mandatory=$true)][string]$EvidenceDirectory)
# QA artifact only: arrange the actual browser screenshots for visual review.
Add-Type -AssemblyName System.Drawing
$scenarios=@('real','statuses','zero','long-labels','large','month-spikes','five-rows')
foreach($theme in @('light','dark')) {
  foreach($width in @(360,768,1000,1440)) {
    $thumbWidth=480
    $first=[Drawing.Image]::FromFile((Join-Path $EvidenceDirectory "$theme-$width-real.jpg"))
    $thumbHeight=[int]($first.Height*$thumbWidth/$first.Width)
    $first.Dispose()
    $cellHeight=$thumbHeight+28
    $sheet=New-Object Drawing.Bitmap(960,($cellHeight*4))
    $graphics=[Drawing.Graphics]::FromImage($sheet)
    $graphics.Clear([Drawing.Color]::White)
    $graphics.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $font=New-Object Drawing.Font('Arial',12)
    for($i=0;$i -lt $scenarios.Count;$i++) {
      $x=($i%2)*$thumbWidth
      $y=[int][Math]::Floor($i/2)*$cellHeight
      $graphics.DrawString("$theme $width - $($scenarios[$i])",$font,[Drawing.Brushes]::Black,$x,($y+3))
      $shot=[Drawing.Image]::FromFile((Join-Path $EvidenceDirectory "$theme-$width-$($scenarios[$i]).jpg"))
      $graphics.DrawImage($shot,$x,($y+28),$thumbWidth,$thumbHeight)
      $shot.Dispose()
    }
    $sheet.Save((Join-Path $EvidenceDirectory "review-$theme-$width.jpg"),[Drawing.Imaging.ImageFormat]::Jpeg)
    $graphics.Dispose();$font.Dispose();$sheet.Dispose()
  }
}
