Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# 🔧 How many diagonal watermark lines to draw
$diagonalLines = 7

# Get current user and device name
$fullUser = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$username = $fullUser.Split('\')[-1]
$deviceName = $env:COMPUTERNAME

# Escape strings for C#
$escapedDevice = $deviceName.Replace('"','\"')

# C# code (NO string interpolation)
$code = @"
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;

public class WatermarkForm : Form
{
    private string deviceName;
    private string watermarkText;
    private int diagonalLines;
    private Timer timer;

    public WatermarkForm(string deviceName, int diagonalLines)
    {
        this.deviceName = deviceName;
        this.diagonalLines = diagonalLines;

        this.FormBorderStyle = FormBorderStyle.None;
        this.TopMost = true;
        this.Bounds = SystemInformation.VirtualScreen;
        this.StartPosition = FormStartPosition.Manual;
        this.ShowInTaskbar = false;
        this.BackColor = Color.FromArgb(150, 170, 240);
        this.TransparencyKey = Color.FromArgb(150, 170, 240);
        this.Opacity = 0.30;
        this.DoubleBuffered = true;

        UpdateWatermarkText();

        timer = new Timer();
        timer.Interval = 60000; // 1 minute
        timer.Tick += Timer_Tick;
        timer.Start();
    }

    private void Timer_Tick(object sender, EventArgs e)
    {
        UpdateWatermarkText();
        this.Invalidate(); // force repaint
    }

    private void UpdateWatermarkText()
    {
        string dateTime = DateTime.Now.ToString("dd-MM-yyyy   HH:mm");
        this.watermarkText = deviceName + "   " + dateTime;
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        Graphics g = e.Graphics;
        g.SmoothingMode = SmoothingMode.AntiAlias;
        Font font = new Font("Arial Narrow", 14, FontStyle.Regular);
        Brush brush = new SolidBrush(Color.FromArgb(60, Color.LightGray));

        int width = this.Width;
        int height = this.Height;
        g.RotateTransform(-45);

        double diagonalLength = Math.Sqrt(width * width + height * height);
        float spacing = (float)(diagonalLength / (diagonalLines + 1));

        for (int i = 1; i <= diagonalLines; i++)
        {
            float y = spacing * i;

            for (int x = -width * 2; x < width * 2; x += 300)
            {
                g.DrawString(watermarkText, font, brush, x, y);
            }
        }

        g.ResetTransform();
    }
}
"@

# Compile C# code
Add-Type -TypeDefinition $code -ReferencedAssemblies 'System.Windows.Forms.dll','System.Drawing.dll'

# Create and run the form
$form = New-Object WatermarkForm($escapedDevice, $diagonalLines)
$form.Show()
[System.Windows.Forms.Application]::Run($form)
