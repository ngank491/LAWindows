# LAWindows - Dọn dẹp, gỡ ứng dụng sạch và tối ưu Windows 10/11
# Chạy bằng Start-LAWindows.cmd (tự xin quyền Administrator).
param([switch]$NoElevate, [switch]$LoadOnly, [string]$RenderTo)

$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin -and -not $NoElevate -and -not $LoadOnly -and -not $RenderTo) {
    try {
        Start-Process powershell.exe -Verb RunAs -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-WindowStyle', 'Hidden', '-File', "`"$PSCommandPath`"")
    } catch { Write-Host 'Cần quyền Administrator để chạy LAWindows.' -ForegroundColor Red }
    exit
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms
. "$here\lib\Common.ps1"
. "$here\lib\Cleaner.ps1"
. "$here\lib\Uninstaller.ps1"
. "$here\lib\Startup.ps1"
. "$here\lib\Tweaks.ps1"
. "$here\lib\DiskUsage.ps1"
. "$here\lib\Duplicates.ps1"
. "$here\lib\Projects.ps1"
. "$here\lib\AppInstaller.ps1"
. "$here\lib\Profile.ps1"
. "$here\lib\Schedule.ps1"
. "$here\lib\Updates.ps1"
. "$here\lib\Drivers.ps1"
. "$here\lib\Broken.ps1"
. "$here\lib\SysInfo.ps1"
. "$here\lib\Updater.ps1"
. "$here\lib\Processes.ps1"
. "$here\lib\Services.ps1"
. "$here\lib\QuickFix.ps1"
. "$here\lib\PrinterFix.ps1"
. "$here\lib\Health.ps1"
Initialize-TWEnvironment
$script:TWInteractive = -not $RenderTo

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="LAWindows – Dọn dẹp &amp; Tối ưu Windows" Width="1280" Height="800" MinWidth="960" MinHeight="580"
        WindowStartupLocation="CenterScreen" Background="#F3F5F9" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Padding" Value="14,7"/>
      <Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="Background" Value="White"/>
      <Setter Property="Foreground" Value="#1E293B"/>
      <Setter Property="BorderBrush" Value="#CBD5E1"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" CornerRadius="6" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="Opacity" Value="0.85"/></Trigger>
              <Trigger Property="IsPressed" Value="True"><Setter TargetName="bd" Property="Opacity" Value="0.7"/></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="bd" Property="Opacity" Value="0.4"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#2563EB"/><Setter Property="Foreground" Value="White"/><Setter Property="BorderBrush" Value="#2563EB"/><Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style x:Key="Danger" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#DC2626"/><Setter Property="Foreground" Value="White"/><Setter Property="BorderBrush" Value="#DC2626"/><Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style TargetType="CheckBox"><Setter Property="VerticalAlignment" Value="Center"/><Setter Property="Margin" Value="0,0,14,0"/></Style>
    <Style TargetType="TextBox"><Setter Property="Padding" Value="6,5"/><Setter Property="BorderBrush" Value="#CBD5E1"/><Setter Property="VerticalContentAlignment" Value="Center"/></Style>
    <Style TargetType="DataGrid">
      <Setter Property="AutoGenerateColumns" Value="False"/><Setter Property="CanUserAddRows" Value="False"/><Setter Property="CanUserDeleteRows" Value="False"/>
      <Setter Property="IsReadOnly" Value="True"/><Setter Property="HeadersVisibility" Value="Column"/><Setter Property="GridLinesVisibility" Value="Horizontal"/>
      <Setter Property="HorizontalGridLinesBrush" Value="#EEF2F7"/><Setter Property="Background" Value="White"/><Setter Property="BorderBrush" Value="#E2E8F0"/>
      <Setter Property="RowHeight" Value="30"/><Setter Property="AlternatingRowBackground" Value="#FAFBFD"/><Setter Property="SelectionMode" Value="Extended"/>
      <Setter Property="EnableRowVirtualization" Value="True"/>
    </Style>
    <Style TargetType="DataGridColumnHeader">
      <Setter Property="Background" Value="#F1F5F9"/><Setter Property="Padding" Value="8,7"/><Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="BorderBrush" Value="#E2E8F0"/><Setter Property="BorderThickness" Value="0,0,1,1"/><Setter Property="Foreground" Value="#334155"/>
    </Style>
    <Style TargetType="DataGridCell">
      <Setter Property="BorderThickness" Value="0"/><Setter Property="Padding" Value="6,0"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="DataGridCell">
            <Border Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}"><ContentPresenter VerticalAlignment="Center"/></Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
      <Style.Triggers>
        <Trigger Property="IsSelected" Value="True"><Setter Property="Background" Value="#DBEAFE"/><Setter Property="Foreground" Value="#0F172A"/></Trigger>
      </Style.Triggers>
    </Style>
    <Style TargetType="TabItem">
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="TabItem">
            <Border x:Name="bd" Padding="12,6" Margin="0,0,4,2" Background="Transparent" BorderThickness="3,0,0,0" BorderBrush="Transparent" CornerRadius="6" TextElement.Foreground="#475569">
              <ContentPresenter ContentSource="Header" TextElement.FontSize="13.5"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="Background" Value="#E8EEFB"/></Trigger>
              <Trigger Property="IsSelected" Value="True">
                <Setter TargetName="bd" Property="BorderBrush" Value="#2563EB"/><Setter TargetName="bd" Property="Background" Value="White"/>
                <Setter TargetName="bd" Property="TextElement.Foreground" Value="#1D4ED8"/><Setter TargetName="bd" Property="TextElement.FontWeight" Value="SemiBold"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="LevelText" TargetType="TextBlock">
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Style.Triggers>
        <DataTrigger Binding="{Binding Status}" Value="Cần xử lý"><Setter Property="Foreground" Value="#B91C1C"/></DataTrigger>
        <DataTrigger Binding="{Binding Status}" Value="Nên xem"><Setter Property="Foreground" Value="#B45309"/></DataTrigger>
        <DataTrigger Binding="{Binding Status}" Value="Tốt"><Setter Property="Foreground" Value="#15803D"/></DataTrigger>
        <DataTrigger Binding="{Binding Status}" Value="Thông tin"><Setter Property="Foreground" Value="#64748B"/><Setter Property="FontWeight" Value="Normal"/></DataTrigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="Card" TargetType="Border">
      <Setter Property="Background" Value="White"/><Setter Property="BorderBrush" Value="#E2E8F0"/><Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="8"/><Setter Property="Padding" Value="16"/><Setter Property="Margin" Value="0,0,12,12"/><Setter Property="Width" Value="345"/>
    </Style>
    <Style x:Key="Hint" TargetType="TextBlock"><Setter Property="Foreground" Value="#64748B"/><Setter Property="TextWrapping" Value="Wrap"/></Style>
    <DataTemplate x:Key="CheckCell">
      <CheckBox IsChecked="{Binding Selected, UpdateSourceTrigger=PropertyChanged}" HorizontalAlignment="Center" Margin="0"/>
    </DataTemplate>
  </Window.Resources>

  <DockPanel>
    <!-- Header -->
    <Border DockPanel.Dock="Top" Background="#0F172A" Padding="20,14">
      <DockPanel>
        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center" Margin="20,0,0,0">
          <Button Name="UpdateBanner" Visibility="Collapsed" Background="#16A34A" Foreground="White" BorderBrush="#16A34A" FontWeight="SemiBold" ToolTip="Tải và cài bản mới từ GitHub"/>
          <Button Name="ImportBtn" Content="📂 Nhập cấu hình" Background="#1E293B" Foreground="#E2E8F0" BorderBrush="#334155" ToolTip="Tick sẵn các lựa chọn từ file cấu hình (không tự chạy)"/>
          <Button Name="ExportBtn" Content="💾 Xuất cấu hình" Background="#1E293B" Foreground="#E2E8F0" BorderBrush="#334155" Margin="0" ToolTip="Lưu các mục đang tick ở mọi tab ra file để dùng lại hoặc áp dụng cho máy khác"/>
        </StackPanel>
        <StackPanel DockPanel.Dock="Right" VerticalAlignment="Center" HorizontalAlignment="Right">
          <TextBlock Name="SysInfo" Foreground="#CBD5E1" HorizontalAlignment="Right"/>
          <TextBlock Name="AdminInfo" Foreground="#94A3B8" HorizontalAlignment="Right" Margin="0,2,0,0"/>
        </StackPanel>
        <Border Background="White" CornerRadius="9" Width="46" Height="46" Padding="4" Margin="0,0,12,0" VerticalAlignment="Center">
          <Image Name="HeaderLogo" RenderOptions.BitmapScalingMode="HighQuality"/>
        </Border>
        <StackPanel VerticalAlignment="Center">
          <TextBlock Text="LAWindows" Foreground="White" FontSize="22" FontWeight="Bold"/>
          <TextBlock Name="SubTitle" Text="Dọn rác • Gỡ ứng dụng sạch • Tối ưu Windows 10/11" Foreground="#94A3B8"/>
        </StackPanel>
      </DockPanel>
    </Border>

    <!-- Status bar -->
    <Border DockPanel.Dock="Bottom" Background="White" BorderBrush="#E2E8F0" BorderThickness="0,1,0,0" Padding="16,8">
      <DockPanel>
        <Button Name="CancelButton" DockPanel.Dock="Right" Content="Dừng" IsEnabled="False" Margin="8,0,0,0" Padding="12,4"/>
        <ProgressBar Name="Progress" DockPanel.Dock="Right" Width="220" Height="8" Visibility="Collapsed" Foreground="#2563EB"/>
        <TextBlock DockPanel.Dock="Right" VerticalAlignment="Center" Margin="16,0,12,0" Foreground="#64748B">Phát triển bởi <Hyperlink NavigateUri="https://linhanhdigital.com" Foreground="#1D4ED8" ToolTip="linhanhdigital.com">Linh Anh Digital</Hyperlink></TextBlock>
        <TextBlock Name="StatusText" Text="Sẵn sàng" VerticalAlignment="Center" Foreground="#334155" TextTrimming="CharacterEllipsis"/>
      </DockPanel>
    </Border>

    <TabControl Name="Tabs" Margin="12,12,16,8" Background="Transparent" BorderThickness="0" Padding="16,0,0,0" TabStripPlacement="Left">
      <TabControl.Template>
        <ControlTemplate TargetType="TabControl">
          <DockPanel>
            <ScrollViewer DockPanel.Dock="Left" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Focusable="False">
              <StackPanel IsItemsHost="True" KeyboardNavigation.TabNavigation="Once"/>
            </ScrollViewer>
            <ContentPresenter ContentSource="SelectedContent" Margin="{TemplateBinding Padding}"/>
          </DockPanel>
        </ControlTemplate>
      </TabControl.Template>

      <!-- ===== Tong quan ===== -->
      <TabItem Name="TabHome" Header="🏠  Tổng quan">
        <DockPanel Margin="0,4,0,0">
          <Border DockPanel.Dock="Top" Background="White" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="10" Padding="20,16" Margin="0,0,0,12">
            <DockPanel>
              <Grid DockPanel.Dock="Left" Width="108" Height="108" Margin="0,0,24,0">
                <Ellipse Name="HomeRing" Stroke="#CBD5E1" StrokeThickness="9"/>
                <StackPanel VerticalAlignment="Center" HorizontalAlignment="Center">
                  <TextBlock Name="HomeScore" Text="–" FontSize="34" FontWeight="Bold" HorizontalAlignment="Center" Foreground="#0F172A"/>
                  <TextBlock Text="điểm" HorizontalAlignment="Center" Foreground="#64748B" FontSize="12"/>
                </StackPanel>
              </Grid>
              <StackPanel VerticalAlignment="Center">
                <TextBlock Name="HomeLevel" Text="Đang kiểm tra máy…" FontSize="20" FontWeight="SemiBold" Foreground="#0F172A"/>
                <TextBlock Name="HomeSummary" Style="{StaticResource Hint}" Margin="0,4,0,12"/>
                <WrapPanel>
                  <Button Name="HomeOptimizeBtn" Content="⚡ Tối ưu 1 chạm" Style="{StaticResource Primary}" Padding="20,8" FontSize="14"/>
                  <Button Name="HomeRefreshBtn" Content="Kiểm tra lại"/>
                </WrapPanel>
              </StackPanel>
            </DockPanel>
          </Border>
          <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,8,0,0" Text="Tối ưu 1 chạm chỉ làm việc an toàn: dọn các mục rác được chọn sẵn ở tab Dọn rác, xóa bộ nhớ đệm DNS và thu gọn RAM của chương trình chạy nền. Không gỡ phần mềm, không đổi cài đặt Windows."/>
          <DataGrid Name="HomeGrid" SelectionMode="Single" RowHeight="NaN" MinRowHeight="34">
            <DataGrid.Columns>
              <DataGridTextColumn Header="Hạng mục" Binding="{Binding Name}" Width="150"/>
              <DataGridTextColumn Header="Hiện trạng" Binding="{Binding Description}" Width="1.3*"/>
              <DataGridTemplateColumn Header="Đánh giá" Width="95">
                <DataGridTemplateColumn.CellTemplate><DataTemplate><TextBlock Text="{Binding Status}" Style="{StaticResource LevelText}" VerticalAlignment="Center"/></DataTemplate></DataGridTemplateColumn.CellTemplate>
              </DataGridTemplateColumn>
              <DataGridTemplateColumn Header="Gợi ý" Width="2*">
                <DataGridTemplateColumn.CellTemplate><DataTemplate><TextBlock Text="{Binding Extra}" TextWrapping="Wrap" Foreground="#334155" Margin="0,4" VerticalAlignment="Center"/></DataTemplate></DataGridTemplateColumn.CellTemplate>
              </DataGridTemplateColumn>
              <DataGridTemplateColumn Header="" Width="80">
                <DataGridTemplateColumn.CellTemplate><DataTemplate>
                  <Button Content="Đi tới" Tag="{Binding Path}" Padding="10,2" Margin="0,3" FontSize="12">
                    <Button.Style><Style TargetType="Button" BasedOn="{StaticResource {x:Type Button}}"><Style.Triggers>
                      <DataTrigger Binding="{Binding Path}" Value=""><Setter Property="Visibility" Value="Collapsed"/></DataTrigger>
                      <DataTrigger Binding="{Binding Path}" Value="{x:Null}"><Setter Property="Visibility" Value="Collapsed"/></DataTrigger>
                    </Style.Triggers></Style></Button.Style>
                  </Button>
                </DataTemplate></DataGridTemplateColumn.CellTemplate>
              </DataGridTemplateColumn>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Don rac ===== -->
      <TabItem Name="TabClean" Header="🧹  Dọn rác">
        <DockPanel Margin="0,4,0,0">
          <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,10">
            <Button Name="CleanScanBtn" Content="1. Quét (xem trước)" Style="{StaticResource Primary}"/>
            <Button Name="CleanRunBtn" Content="2. Dọn dẹp mục đã chọn" Style="{StaticResource Danger}"/>
            <Button Name="CleanDefaultBtn" Content="Chọn mặc định"/>
            <Button Name="CleanAllBtn" Content="Chọn tất cả"/>
            <Button Name="CleanNoneBtn" Content="Bỏ chọn"/>
            <Button Name="ScheduleBtn" Content="⏰ Lên lịch tự động…"/>
            <TextBlock Name="CleanSummary" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#0F766E" Margin="8,0,0,0"/>
          </StackPanel>
          <TextBlock Name="ScheduleInfo" DockPanel.Dock="Top" Foreground="#475569" Margin="2,0,0,8"/>
          <Border DockPanel.Dock="Bottom" Background="White" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="6" Padding="12,8" Margin="0,10,0,0">
            <TextBlock Text="{Binding SelectedItem.Description, ElementName=CleanerGrid}" Style="{StaticResource Hint}" MinHeight="18"/>
          </Border>
          <DataGrid Name="CleanerGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Nhóm" Binding="{Binding Group}" Width="110"/>
              <DataGridTextColumn Header="Mục dọn dẹp" Binding="{Binding Name}" Width="*"/>
              <DataGridTextColumn Header="Số file" Binding="{Binding CountText}" SortMemberPath="Count" Width="90"/>
              <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="110"/>
              <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="320"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Go ung dung ===== -->
      <TabItem Name="TabApps" Header="📦  Gỡ ứng dụng">
        <DockPanel Margin="0,4,0,0">
          <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8">
            <TextBlock Text="Tìm:" VerticalAlignment="Center" Margin="0,0,6,0"/>
            <TextBox Name="AppSearch" Width="260" Margin="0,0,10,0"/>
            <CheckBox Name="ShowStore" Content="Hiện ứng dụng Store" IsChecked="True"/>
            <CheckBox Name="ShowSystem" Content="Hiện thành phần hệ thống"/>
            <Button Name="AppRefreshBtn" Content="Làm mới"/>
            <TextBlock Name="AppCount" VerticalAlignment="Center" Foreground="#64748B" HorizontalAlignment="Right"/>
          </DockPanel>
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <Button Name="AppUninstallBtn" Content="Gỡ ứng dụng đã chọn" Style="{StaticResource Danger}"/>
            <Button Name="AppBloatBtn" Content="Chọn bloatware gợi ý"/>
            <Button Name="AppLeftoverBtn" Content="Dọn mục hỏng / quét phần sót"/>
            <Button Name="AppNoneBtn" Content="Bỏ chọn"/>
            <CheckBox Name="OptQuiet" Content="Gỡ im lặng khi có thể" IsChecked="True" Margin="8,0,14,0"/>
            <CheckBox Name="OptLeftover" Content="Quét phần sót sau khi gỡ" IsChecked="True"/>
            <CheckBox Name="OptRestore" Content="Tạo điểm khôi phục trước" IsChecked="True"/>
            <CheckBox Name="OptAllUsers" Content="Store: gỡ cho mọi tài khoản"/>
          </WrapPanel>
          <Border DockPanel.Dock="Bottom" Background="White" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="6" Padding="12,8" Margin="0,10,0,0">
            <TextBlock Text="{Binding SelectedItem.Path, ElementName=AppGrid}" Style="{StaticResource Hint}" MinHeight="18"/>
          </Border>
          <DataGrid Name="AppGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Tên ứng dụng" Binding="{Binding Name}" Width="2*"/>
              <DataGridTextColumn Header="Nhà phát hành" Binding="{Binding Publisher}" Width="*"/>
              <DataGridTextColumn Header="Phiên bản" Binding="{Binding Version}" Width="110"/>
              <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="95"/>
              <DataGridTextColumn Header="Ngày cài" Binding="{Binding Extra}" Width="90"/>
              <DataGridTextColumn Header="Loại" Binding="{Binding Kind}" Width="105"/>
              <DataGridTextColumn Header="Ghi chú" Binding="{Binding Status}" Width="190"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Cai phan mem ===== -->
      <TabItem Name="TabInstall" Header="📥  Cài phần mềm">
        <DockPanel Margin="0,4,0,0">
          <DockPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <Button Name="InstRunBtn" Content="Cài phần mềm đã chọn" Style="{StaticResource Primary}"/>
            <Button Name="InstNoneBtn" Content="Bỏ chọn"/>
            <Button Name="InstRefreshBtn" Content="Kiểm tra lại đã cài"/>
            <TextBlock Text="Tìm:" VerticalAlignment="Center" Margin="8,0,6,0"/>
            <TextBox Name="InstSearch" Width="200"/>
            <TextBlock Name="InstInfo" VerticalAlignment="Center" Foreground="#64748B" Margin="12,0,0,0" TextTrimming="CharacterEllipsis"/>
          </DockPanel>
          <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,10,0,0"
                     Text="Cài im lặng bằng winget từ kho chính thức của Microsoft; phần mềm đã có trên máy sẽ được bỏ qua. Khi cài, LAWindows đồng ý điều khoản cấp phép của từng gói thay bạn."/>
          <DataGrid Name="InstGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Nhóm" Binding="{Binding Group}" Width="170"/>
              <DataGridTextColumn Header="Phần mềm" Binding="{Binding Name}" Width="200"/>
              <DataGridTextColumn Header="Mô tả" Binding="{Binding Description}" Width="*"/>
              <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="190"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Cap nhat phan mem ===== -->
      <TabItem Name="TabUpdates" Header="🔄  Cập nhật phần mềm">
        <DockPanel Margin="0,4,0,0">
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <Button Name="UpdRunBtn" Content="Cập nhật mục đã chọn" Style="{StaticResource Primary}"/>
            <Button Name="UpdAllBtn" Content="Chọn tất cả"/>
            <Button Name="UpdNoneBtn" Content="Bỏ chọn"/>
            <Button Name="UpdRefreshBtn" Content="Kiểm tra lại"/>
            <TextBlock Name="UpdInfo" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#0F766E" Margin="8,0,0,0"/>
          </WrapPanel>
          <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,10,0,0"
                     Text="Danh sách lấy từ winget (kho chính thức của Microsoft). Ứng dụng đang mở có thể bị đóng khi cập nhật – hãy lưu công việc trước. Phần mềm tự cập nhật được (Chrome, Edge…) có thể không hiện ở đây."/>
          <DataGrid Name="UpdGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Phần mềm" Binding="{Binding Name}" Width="2*"/>
              <DataGridTextColumn Header="Mã winget" Binding="{Binding Path}" Width="*"/>
              <DataGridTextColumn Header="Đang dùng" Binding="{Binding Version}" Width="120"/>
              <DataGridTextColumn Header="Bản mới" Binding="{Binding Extra}" Width="120"/>
              <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="170"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Khoi dong ===== -->
      <TabItem Name="TabStartup" Header="🚀  Khởi động">
        <DockPanel Margin="0,4,0,0">
          <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,10">
            <Button Name="StartDisableBtn" Content="Tắt khởi động cùng Windows" Style="{StaticResource Primary}"/>
            <Button Name="StartEnableBtn" Content="Bật lại"/>
            <Button Name="StartDeleteBtn" Content="Xóa mục"/>
            <Button Name="StartOpenBtn" Content="Mở vị trí file"/>
            <Button Name="StartRefreshBtn" Content="Làm mới"/>
          </StackPanel>
          <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,10,0,0"
                     Text="'Tắt' dùng đúng cơ chế của Task Manager nên bật lại được bất cứ lúc nào. 'Xóa' sao lưu registry trước khi xóa (chỉ nên dùng cho mục hỏng)."/>
          <DataGrid Name="StartupGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Tên" Binding="{Binding Name}" Width="230"/>
              <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="130"/>
              <DataGridTextColumn Header="Nguồn" Binding="{Binding Group}" Width="200"/>
              <DataGridTextColumn Header="Lệnh" Binding="{Binding Path}" Width="*"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Toi uu ===== -->
      <!-- ===== Tien trinh ===== -->
      <TabItem Name="TabProc" Header="📈  Tiến trình">
        <DockPanel Margin="0,4,0,0">
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,8">
            <Button Name="ProcRefreshBtn" Content="Làm mới" Style="{StaticResource Primary}"/>
            <Button Name="ProcEndBtn" Content="Đóng chương trình đã chọn" Style="{StaticResource Danger}"/>
            <Button Name="ProcTrimBtn" Content="🧠 Giải phóng RAM"/>
            <Button Name="ProcOpenBtn" Content="Mở vị trí file"/>
            <CheckBox Name="ProcAuto" Content="Tự làm mới mỗi 5 giây" Margin="6,0,14,0"/>
          </WrapPanel>
          <Border DockPanel.Dock="Top" Background="White" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="8" Padding="14,10" Margin="0,0,0,10">
            <DockPanel>
              <TextBlock Name="ProcRamText" DockPanel.Dock="Top" FontWeight="SemiBold" Foreground="#0F172A" Margin="0,0,0,6" Text="RAM"/>
              <ProgressBar Name="ProcRamBar" Height="10" Maximum="100" Foreground="#2563EB" Background="#E2E8F0" BorderThickness="0"/>
            </DockPanel>
          </Border>
          <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,8,0,0" Text="Dòng chữ xám là chương trình hệ thống, không đóng được. Giải phóng RAM thu gọn bộ nhớ của chương trình chạy nền; Windows sẽ nạp lại khi cần nên hiệu quả chỉ tạm thời. Cách bền vững: đóng chương trình không dùng và tắt bớt chương trình khởi động."/>
          <DataGrid Name="ProcGrid">
            <DataGrid.RowStyle>
              <Style TargetType="DataGridRow"><Style.Triggers>
                <DataTrigger Binding="{Binding Status}" Value="Hệ thống"><Setter Property="Foreground" Value="#94A3B8"/></DataTrigger>
                <DataTrigger Binding="{Binding Status}" Value="Không phản hồi"><Setter Property="Foreground" Value="#B91C1C"/></DataTrigger>
              </Style.Triggers></Style>
            </DataGrid.RowStyle>
            <DataGrid.Columns>
              <DataGridTemplateColumn Header="" Width="36" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Chương trình" Binding="{Binding Name}" Width="2*"/>
              <DataGridTextColumn Header="Tên tiến trình" Binding="{Binding Kind}" Width="*"/>
              <DataGridTextColumn Header="Số tiến trình" Binding="{Binding Count}" Width="90"/>
              <DataGridTextColumn Header="RAM" Binding="{Binding SizeText}" SortMemberPath="Size" Width="95"/>
              <DataGridTextColumn Header="CPU" Binding="{Binding Version}" Width="70"/>
              <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="120"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <TabItem Name="TabTweaks" Header="⚙  Tối ưu">
        <DockPanel Margin="0,4,0,0">
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <Button Name="TweakRecBtn" Content="Chọn mục khuyên dùng ★"/>
            <Button Name="TweakLowBtn" Content="Chọn gợi ý cho máy yếu" ToolTip="Giảm hiệu ứng, không cho ứng dụng chạy ngầm, tắt Widgets…"/>
            <Button Name="TweakNoneBtn" Content="Bỏ chọn"/>
            <Button Name="TweakApplyBtn" Content="Áp dụng mục đã chọn" Style="{StaticResource Primary}"/>
            <Button Name="TweakRevertBtn" Content="Hoàn tác mục đã chọn"/>
            <Button Name="TweakRefreshBtn" Content="Kiểm tra lại trạng thái"/>
            <CheckBox Name="TweakRestore" Content="Tạo điểm khôi phục trước khi áp dụng" IsChecked="True" Margin="8,0,0,0"/>
          </WrapPanel>
          <Border DockPanel.Dock="Bottom" Background="White" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="6" Padding="12,8" Margin="0,10,0,0">
            <TextBlock Text="{Binding SelectedItem.Description, ElementName=TweakGrid}" Style="{StaticResource Hint}" MinHeight="18"/>
          </Border>
          <DataGrid Name="TweakGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="" Binding="{Binding Extra}" Width="30"/>
              <DataGridTextColumn Header="Nhóm" Binding="{Binding Group}" Width="160"/>
              <DataGridTextColumn Header="Tinh chỉnh" Binding="{Binding Name}" Width="*"/>
              <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="150"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Dich vu & nguon ===== -->
      <TabItem Name="TabSvc" Header="🧰  Dịch vụ &amp; nguồn">
        <DockPanel Margin="0,4,0,0">
          <WrapPanel DockPanel.Dock="Top">
            <Border Style="{StaticResource Card}" Width="420">
              <StackPanel>
                <TextBlock Text="Chế độ nguồn" FontWeight="SemiBold" FontSize="14" Foreground="#0F172A"/>
                <TextBlock Name="PwrInfo" Style="{StaticResource Hint}" Margin="0,4,0,10"/>
                <WrapPanel>
                  <ComboBox Name="PwrCombo" Width="200" Margin="0,0,8,4" DisplayMemberPath="Name"/>
                  <Button Name="PwrApplyBtn" Content="Áp dụng"/>
                  <Button Name="PwrUltBtn" Content="+ Hiệu suất tối đa"/>
                </WrapPanel>
              </StackPanel>
            </Border>
            <Border Style="{StaticResource Card}" Width="420">
              <StackPanel>
                <TextBlock Text="Tạm dừng Windows Update" FontWeight="SemiBold" FontSize="14" Foreground="#0F172A"/>
                <TextBlock Name="WuInfo" Style="{StaticResource Hint}" Margin="0,4,0,10"/>
                <WrapPanel>
                  <ComboBox Name="WuWeeks" Width="110" Margin="0,0,8,4" SelectedIndex="0">
                    <ComboBoxItem Content="1 tuần"/><ComboBoxItem Content="2 tuần"/><ComboBoxItem Content="3 tuần"/><ComboBoxItem Content="4 tuần"/><ComboBoxItem Content="5 tuần"/>
                  </ComboBox>
                  <Button Name="WuPauseBtn" Content="Tạm dừng"/>
                  <Button Name="WuResumeBtn" Content="Cho chạy lại"/>
                </WrapPanel>
              </StackPanel>
            </Border>
          </WrapPanel>
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,8">
            <Button Name="SvcRecBtn" Content="Chọn mục gợi ý ★" Style="{StaticResource Primary}"/>
            <Button Name="SvcDisableBtn" Content="Tắt dịch vụ đã chọn" Style="{StaticResource Danger}"/>
            <Button Name="SvcRestoreBtn" Content="Khôi phục mục đã chọn"/>
            <Button Name="SvcRefreshBtn" Content="Làm mới"/>
            <TextBlock Name="SvcSummary" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#0F766E" Margin="8,0,0,0"/>
          </WrapPanel>
          <TextBlock DockPanel.Dock="Bottom" Text="{Binding SelectedItem.Description, ElementName=SvcGrid}" Style="{StaticResource Hint}" MinHeight="36" Margin="0,8,0,0"/>
          <DataGrid Name="SvcGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Header="" Width="36" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Dịch vụ" Binding="{Binding Name}" Width="2*"/>
              <DataGridTextColumn Header="Nhóm" Binding="{Binding Group}" Width="110"/>
              <DataGridTextColumn Header="Khởi động" Binding="{Binding Status}" Width="110"/>
              <DataGridTextColumn Header="Đang chạy" Binding="{Binding Kind}" Width="85"/>
              <DataGridTextColumn Header="Ghi chú" Binding="{Binding Extra}" Width="1.4*"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Dung luong ===== -->
      <TabItem Name="TabDisk" Header="📊  Dung lượng">
        <DockPanel Margin="0,4,0,0">
          <DockPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <Button Name="DiskBrowseBtn" Content="Chọn thư mục..." DockPanel.Dock="Left"/>
            <Button Name="DiskUpBtn" Content="⬆ Lên" DockPanel.Dock="Left"/>
            <Button Name="DiskScanBtn" Content="Phân tích" Style="{StaticResource Primary}" DockPanel.Dock="Right" Margin="8,0,0,0"/>
            <Button Name="DiskOpenBtn" Content="Mở trong Explorer" DockPanel.Dock="Right" Margin="8,0,0,0"/>
            <TextBox Name="DiskPath"/>
          </DockPanel>
          <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,10,0,0" Text="Nhấp đúp vào một thư mục để xem bên trong. Công cụ này chỉ đọc, không xóa gì."/>
          <DataGrid Name="DiskGrid">
            <DataGrid.Columns>
              <DataGridTextColumn Header="Thư mục / file" Binding="{Binding Name}" Width="*"/>
              <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="120"/>
              <DataGridTemplateColumn Header="Tỷ lệ" Width="200" SortMemberPath="Size">
                <DataGridTemplateColumn.CellTemplate>
                  <DataTemplate>
                    <Grid>
                      <ProgressBar Value="{Binding Version}" Maximum="100" Height="14" Foreground="#60A5FA" Background="#F1F5F9" BorderThickness="0"/>
                      <TextBlock Text="{Binding Extra}" HorizontalAlignment="Center" FontSize="11"/>
                    </Grid>
                  </DataTemplate>
                </DataGridTemplateColumn.CellTemplate>
              </DataGridTemplateColumn>
              <DataGridTextColumn Header="Số file" Binding="{Binding CountText}" SortMemberPath="Count" Width="100"/>
              <DataGridTextColumn Header="Ghi chú" Binding="{Binding Status}" Width="180"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== File trung & lon ===== -->
      <TabItem Header="🔁  File trùng &amp; lớn">
        <DockPanel Margin="0,4,0,0">
          <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8">
            <Button Name="DupBrowseBtn" Content="Chọn thư mục..." DockPanel.Dock="Left"/>
            <Button Name="DupScanBtn" Content="Quét" Style="{StaticResource Primary}" DockPanel.Dock="Right" Margin="8,0,0,0"/>
            <TextBox Name="DupPath"/>
          </DockPanel>
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <RadioButton Name="DupModeDup" Content="Tìm file trùng lặp" IsChecked="True" GroupName="dupmode" VerticalAlignment="Center" Margin="0,0,16,0"/>
            <RadioButton Name="DupModeLarge" Content="Tìm file lớn nhất" GroupName="dupmode" VerticalAlignment="Center" Margin="0,0,16,0"/>
            <RadioButton Name="DupModeProj" Content="Dự án lập trình cũ (node__modules, target, .venv…)" GroupName="dupmode" VerticalAlignment="Center" Margin="0,0,16,0"
                         ToolTip="Thư mục thư viện / build của dự án lâu không sửa. Xóa đi thì lần sau chỉ cần chạy lại npm install, cargo build…"/>
            <TextBlock Text="Bỏ qua file nhỏ hơn (MB):" VerticalAlignment="Center" Margin="0,0,6,0"/>
            <TextBox Name="DupMinMB" Text="1" Width="60" Margin="0,0,16,0"/>
            <CheckBox Name="DupSkipSys" Content="Bỏ qua Windows, Program Files, ProgramData, AppData" IsChecked="True"/>
          </WrapPanel>
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <Button Name="DupAutoBtn" Content="Tự chọn bản thừa (giữ bản cũ nhất)"/>
            <Button Name="DupNoneBtn" Content="Bỏ chọn"/>
            <Button Name="DupDeleteBtn" Content="Xóa đã chọn (vào Thùng rác)" Style="{StaticResource Danger}"/>
            <Button Name="DupOpenBtn" Content="Mở vị trí file"/>
            <TextBlock Name="DupSummary" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#0F766E" Margin="8,0,0,0"/>
          </WrapPanel>
          <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,10,0,0"
                     Text="So sánh bằng nội dung (SHA-256), không chỉ theo tên. Không cho xóa hết mọi bản trong một nhóm. File OneDrive chỉ có trên mây được bỏ qua để không bị tải về. Nhấp đúp để mở vị trí file."/>
          <DataGrid Name="DupGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Nhóm" Binding="{Binding Group}" Width="65"/>
              <DataGridTextColumn Header="Tên file" Binding="{Binding Name}" Width="*"/>
              <DataGridTextColumn Header="Thư mục" Binding="{Binding Path}" Width="2*"/>
              <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="100"/>
              <DataGridTextColumn Header="Sửa lần cuối" Binding="{Binding Extra}" Width="125"/>
              <DataGridTextColumn Header="Kết quả" Binding="{Binding Status}" Width="90"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Loi tat & muc hong ===== -->
      <TabItem Name="TabBroken" Header="🔗  Lối tắt &amp; mục hỏng">
        <DockPanel Margin="0,4,0,0">
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <Button Name="BrkScanBtn" Content="Quét lại" Style="{StaticResource Primary}"/>
            <Button Name="BrkAllBtn" Content="Chọn tất cả"/>
            <Button Name="BrkNoneBtn" Content="Bỏ chọn"/>
            <Button Name="BrkDeleteBtn" Content="Xóa mục đã chọn" Style="{StaticResource Danger}"/>
            <Button Name="BrkOpenBtn" Content="Mở vị trí"/>
            <TextBlock Name="BrkSummary" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#0F766E" Margin="8,0,0,0"/>
          </WrapPanel>
          <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,10,0,0"
                     Text="Lối tắt và thư mục rỗng được chuyển vào Thùng rác; khóa registry được sao lưu (.reg) trước khi xóa. Lối tắt trỏ tới USB, ổ mạng hay ổ chưa cắm không bị coi là hỏng. Mục gỡ cài đặt hỏng không được chọn sẵn – hãy xem kỹ."/>
          <DataGrid Name="BrkGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Loại" Binding="{Binding Group}" Width="120"/>
              <DataGridTextColumn Header="Tên" Binding="{Binding Name}" Width="*"/>
              <DataGridTextColumn Header="Ở đâu" Binding="{Binding Extra}" Width="150"/>
              <DataGridTextColumn Header="Chi tiết" Binding="{Binding Description}" Width="2*"/>
              <DataGridTextColumn Header="Kết quả" Binding="{Binding Status}" Width="80"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Driver cu ===== -->
      <TabItem Name="TabDrivers" Header="🧩  Driver cũ">
        <DockPanel Margin="0,4,0,0">
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <Button Name="DrvScanBtn" Content="Quét kho driver" Style="{StaticResource Primary}"/>
            <Button Name="DrvOldBtn" Content="Chọn bản cũ"/>
            <Button Name="DrvNoneBtn" Content="Bỏ chọn"/>
            <Button Name="DrvDeleteBtn" Content="Xóa driver đã chọn" Style="{StaticResource Danger}"/>
            <CheckBox Name="DrvShowAll" Content="Hiện cả driver đang dùng" Margin="8,0,14,0"/>
            <TextBlock Name="DrvSummary" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#0F766E" Text="Bấm Quét kho driver để tìm bản cũ (mất 10–30 giây)."/>
          </WrapPanel>
          <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,10,0,0"
                     Text="Mỗi lần cập nhật driver (card màn hình, âm thanh, máy in…), Windows giữ lại bản cũ trong kho driver. LAWindows chỉ xét driver của hãng thứ ba, luôn giữ bản mới nhất và bản đang dùng; Windows cũng tự từ chối xóa driver đang dùng. Điểm khôi phục được tạo trước khi xóa."/>
          <DataGrid Name="DrvGrid">
            <DataGrid.Columns>
              <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Loại" Binding="{Binding Group}" Width="110"/>
              <DataGridTextColumn Header="Hãng" Binding="{Binding Publisher}" Width="*"/>
              <DataGridTextColumn Header="File .inf" Binding="{Binding Name}" Width="*"/>
              <DataGridTextColumn Header="Phiên bản" Binding="{Binding Version}" Width="120"/>
              <DataGridTextColumn Header="Ngày" Binding="{Binding Extra}" Width="90"/>
              <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="95"/>
              <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="150"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Thong tin may ===== -->
      <!-- ===== May in & mang LAN ===== -->
      <TabItem Name="TabPrint" Header="🖨  Máy in &amp; mạng LAN">
        <DockPanel Margin="0,4,0,0">
          <WrapPanel DockPanel.Dock="Top">
            <Border Style="{StaticResource Card}" Width="360" Padding="14,12">
              <StackPanel>
                <TextBlock Text="1. Máy này là" FontWeight="SemiBold" FontSize="14" Foreground="#0F172A"/>
                <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
                  <RadioButton Name="PrnRoleHost" Content="Máy cắm máy in (chủ)" GroupName="prnrole" Margin="0,0,14,0"/>
                  <RadioButton Name="PrnRoleClient" Content="Máy in qua mạng (khách)" GroupName="prnrole"/>
                </StackPanel>
                <TextBlock Name="PrnRoleHint" Style="{StaticResource Hint}" Margin="0,6,0,0" TextWrapping="Wrap"/>
              </StackPanel>
            </Border>
            <Border Style="{StaticResource Card}" Width="640" Padding="14,12">
              <StackPanel>
                <TextBlock Text="2. Mã lỗi đang gặp (nếu có)" FontWeight="SemiBold" FontSize="14" Foreground="#0F172A"/>
                <WrapPanel Margin="0,8,0,0">
                  <ComboBox Name="PrnErrCombo" Width="440" IsEditable="True" Margin="0,0,8,4"/>
                  <Button Name="PrnErrBtn" Content="Chọn cách sửa" Style="{StaticResource Primary}"/>
                </WrapPanel>
                <TextBlock Name="PrnErrInfo" Style="{StaticResource Hint}" TextWrapping="Wrap" Text="Chọn hoặc gõ mã lỗi Windows báo (vd 0x0000011b), LAWindows chọn sẵn cách sửa."/>
              </StackPanel>
            </Border>
          </WrapPanel>
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,8">
            <Button Name="PrnFixBtn" Content="Sửa mục đã chọn" Style="{StaticResource Primary}"/>
            <Button Name="PrnUndoBtn" Content="Hoàn tác mục đã chọn"/>
            <Button Name="PrnCheckBtn" Content="Kiểm tra lại"/>
            <Button Name="PrnSpoolerBtn" Content="Chạy lại Print Spooler"/>
            <TextBlock Name="PrnSummary" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#0F766E" Margin="8,0,0,0"/>
          </WrapPanel>
          <Border DockPanel.Dock="Bottom" Style="{StaticResource Card}" Width="Auto" Padding="14,10" Margin="0,8,0,0">
            <StackPanel>
              <TextBlock Text="3. Kết nối máy in chia sẻ (làm trên máy khách)" FontWeight="SemiBold" FontSize="14" Foreground="#0F172A"/>
              <WrapPanel Margin="0,6,0,0">
                <TextBlock Text="Tên máy hoặc IP máy cắm máy in:" VerticalAlignment="Center" Margin="0,0,6,4"/>
                <TextBox Name="PrnServer" Width="170" Margin="0,0,8,4"/>
                <Button Name="PrnTestBtn" Content="Kiểm tra máy chủ"/>
                <ComboBox Name="PrnShareCombo" Width="230" Margin="0,0,8,4" DisplayMemberPath="Name"/>
                <Button Name="PrnAddBtn" Content="Thêm máy in"/>
              </WrapPanel>
              <TextBlock Name="PrnTestInfo" Style="{StaticResource Hint}" TextWrapping="Wrap"/>
            </StackPanel>
          </Border>
          <TextBlock DockPanel.Dock="Bottom" Text="{Binding SelectedItem.Description, ElementName=PrnGrid}" Style="{StaticResource Hint}" MinHeight="34" Margin="0,6,0,0" TextWrapping="Wrap"/>
          <DataGrid Name="PrnGrid" MinHeight="190">
            <DataGrid.Columns>
              <DataGridTemplateColumn Header="" Width="36" CellTemplate="{StaticResource CheckCell}"/>
              <DataGridTextColumn Header="Mục kiểm tra" Binding="{Binding Name}" Width="2*"/>
              <DataGridTextColumn Header="Làm trên" Binding="{Binding Group}" Width="115"/>
              <DataGridTextColumn Header="Sửa mã lỗi" Binding="{Binding Extra}" Width="*"/>
              <DataGridTextColumn Header="Hiện trạng" Binding="{Binding Path}" Width="1.5*"/>
              <DataGridTextColumn Header="Đánh giá" Binding="{Binding Status}" Width="140"/>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Sua loi nhanh ===== -->
      <TabItem Name="TabFix" Header="🔧  Sửa lỗi nhanh">
        <DockPanel Margin="0,4,0,0">
          <TextBlock DockPanel.Dock="Top" Style="{StaticResource Hint}" Margin="0,0,0,10" Text="Mỗi thẻ sửa một lỗi hay gặp bằng công cụ có sẵn của Windows. Kết quả từng bước được ghi ở tab Nhật ký. Nếu vẫn lỗi, thử Sửa lỗi file hệ thống (DISM + SFC) ở tab Bảo trì."/>
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <WrapPanel Name="FixPanel"/>
          </ScrollViewer>
        </DockPanel>
      </TabItem>

      <TabItem Name="TabSys" Header="💻  Thông tin máy">
        <DockPanel Margin="0,4,0,0">
          <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <Button Name="SysRefreshBtn" Content="Làm mới" Style="{StaticResource Primary}"/>
            <Button Name="SysSaveBtn" Content="Lưu báo cáo…"/>
            <TextBlock Name="SysSummary" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#0F766E" Margin="8,0,0,0"/>
          </WrapPanel>
          <Border DockPanel.Dock="Bottom" Background="White" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="8" Padding="14,10" Margin="0,10,0,0" MaxHeight="170">
            <DockPanel>
              <TextBlock DockPanel.Dock="Top" Text="Gợi ý cho máy này" FontWeight="SemiBold" Foreground="#0F172A" Margin="0,0,0,6"/>
              <ScrollViewer VerticalScrollBarVisibility="Auto"><TextBlock Name="SysAdvice" TextWrapping="Wrap" Foreground="#334155" LineHeight="20"/></ScrollViewer>
            </DockPanel>
          </Border>
          <DataGrid Name="SysGrid" SelectionMode="Single">
            <DataGrid.Columns>
              <DataGridTextColumn Header="Nhóm" Binding="{Binding Group}" Width="90"/>
              <DataGridTextColumn Header="Mục" Binding="{Binding Name}" Width="*"/>
              <DataGridTextColumn Header="Thông tin" Binding="{Binding Description}" Width="2*"/>
              <DataGridTemplateColumn Header="Đánh giá" Width="100">
                <DataGridTemplateColumn.CellTemplate><DataTemplate><TextBlock Text="{Binding Status}" Style="{StaticResource LevelText}"/></DataTemplate></DataGridTemplateColumn.CellTemplate>
              </DataGridTemplateColumn>
            </DataGrid.Columns>
          </DataGrid>
        </DockPanel>
      </TabItem>

      <!-- ===== Bao tri ===== -->
      <TabItem Header="🛠  Bảo trì">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Margin="0,4,0,0">
          <WrapPanel Name="MaintPanel"/>
        </ScrollViewer>
      </TabItem>

      <!-- ===== Nhat ky ===== -->
      <TabItem Header="📝  Nhật ký">
        <DockPanel Margin="0,4,0,0">
          <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,10">
            <Button Name="LogOpenBtn" Content="Mở thư mục nhật ký &amp; sao lưu"/>
            <Button Name="LogClearBtn" Content="Xóa màn hình"/>
          </StackPanel>
          <TextBox Name="LogBox" IsReadOnly="True" FontFamily="Consolas" FontSize="12" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto" TextWrapping="NoWrap" Background="White"/>
        </DockPanel>
      </TabItem>

      <!-- ===== Gioi thieu ===== -->
      <TabItem Name="TabAbout" Header="ℹ  Giới thiệu">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Margin="0,4,0,0">
          <StackPanel MaxWidth="860" HorizontalAlignment="Left" Margin="0,0,12,12">
            <Border Background="White" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="10" Padding="20" Margin="0,0,0,12">
              <DockPanel>
                <Image Name="AboutLogo" DockPanel.Dock="Left" Width="96" Height="96" Margin="0,0,20,0" VerticalAlignment="Top" RenderOptions.BitmapScalingMode="HighQuality"/>
                <StackPanel>
                  <TextBlock Text="LAWindows" FontSize="26" FontWeight="Bold" Foreground="#0F172A"/>
                  <TextBlock Name="AboutVersion" Foreground="#64748B" Margin="0,2,0,8"/>
                  <TextBlock TextWrapping="Wrap" Foreground="#334155" LineHeight="20">Dọn rác, gỡ ứng dụng sạch và tối ưu Windows 10/11 trong một phần mềm nhỏ gọn, giao diện tiếng Việt, chạy tốt cả trên máy cấu hình yếu. Miễn phí, mã nguồn mở và tự cập nhật từ GitHub.</TextBlock>
                  <WrapPanel Margin="0,12,0,0">
                    <Button Name="AboutUpdateBtn" Content="🔄 Kiểm tra bản mới" Style="{StaticResource Primary}"/>
                    <Button Name="AboutGithubBtn" Content="Mã nguồn trên GitHub"/>
                    <Button Name="AboutChangesBtn" Content="Có gì mới"/>
                  </WrapPanel>
                </StackPanel>
              </DockPanel>
            </Border>

            <TextBlock Text="Đơn vị phát triển" FontSize="15" FontWeight="SemiBold" Foreground="#0F172A" Margin="2,4,0,8"/>
            <Border Background="White" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="10" Padding="20" Margin="0,0,0,12">
              <StackPanel>
                <DockPanel Margin="0,0,0,10">
                  <Border DockPanel.Dock="Left" Width="52" Height="52" CornerRadius="10" Background="White" BorderBrush="#E2E8F0" BorderThickness="1" Padding="4" Margin="0,0,14,0">
                    <Image Name="CreatorLogo" RenderOptions.BitmapScalingMode="HighQuality"/>
                  </Border>
                  <StackPanel VerticalAlignment="Center">
                    <TextBlock Text="Linh Anh Digital" FontSize="18" FontWeight="Bold" Foreground="#0D3A8E"/>
                    <TextBlock Text="“Xây nền tảng số – Mở lối tăng trưởng.”" FontStyle="Italic" Foreground="#2563EB" Margin="0,2,0,0"/>
                  </StackPanel>
                </DockPanel>
                <TextBlock TextWrapping="Wrap" Foreground="#334155" LineHeight="20">LAWindows được Linh Anh Digital lên ý tưởng và phát triển, với mong muốn giúp máy tính Windows của người Việt chạy nhanh, gọn và sạch hơn mà không cần nhiều kiến thức kỹ thuật. Linh Anh Digital đồng hành cùng cá nhân và doanh nghiệp trong <Bold>thiết kế website</Bold>, <Bold>SEO</Bold> và <Bold>Digital Marketing</Bold>, ứng dụng công nghệ và AI để giải quyết bài toán thực tế.</TextBlock>
                <WrapPanel Margin="0,12,0,4">
                  <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="https://linhanhdigital.com">🌐 linhanhdigital.com</Hyperlink></TextBlock>
                  <TextBlock Margin="0,0,22,6" Foreground="#334155">📞 0328 083 886</TextBlock>
                  <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="https://zalo.me/0328083886">💬 Zalo</Hyperlink></TextBlock>
                  <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="mailto:linhanhdigital@gmail.com">✉ linhanhdigital@gmail.com</Hyperlink></TextBlock>
                  <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="https://www.facebook.com/linhanhdigital/">📘 Facebook</Hyperlink></TextBlock>
                  <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="https://www.tiktok.com/@linhanhdigital">🎵 TikTok @linhanhdigital</Hyperlink></TextBlock>
                </WrapPanel>
                <TextBlock Foreground="#64748B" FontSize="12">📍 Kim Ngọc 1, Bắc Tiên Hưng, Hưng Yên  ·  🕗 Thứ Hai – Thứ Bảy, 8:00 – 17:30</TextBlock>
              </StackPanel>
            </Border>

            <TextBlock Text="Lưu ý" FontSize="15" FontWeight="SemiBold" Foreground="#0F172A" Margin="2,4,0,8"/>
            <TextBlock TextWrapping="Wrap" Style="{StaticResource Hint}" LineHeight="19" Margin="2,0,0,12">LAWindows thay đổi cài đặt hệ thống nên hãy tạo điểm khôi phục (tab Bảo trì) trước khi tinh chỉnh hay xóa driver. File bị xóa được chuyển vào Thùng rác và registry được sao lưu thành file .reg trước khi xóa. Mọi dữ liệu nằm trên máy này; LAWindows chỉ kết nối GitHub để kiểm tra bản mới và winget khi bạn cài hoặc cập nhật phần mềm.</TextBlock>
            <TextBlock Foreground="#64748B" FontSize="12" Margin="2,0,0,0">© 2026 LAWindows · Ý tưởng &amp; phát triển bởi <Hyperlink NavigateUri="https://linhanhdigital.com">Linh Anh Digital</Hyperlink> · Mã nguồn theo giấy phép MIT</TextBlock>
          </StackPanel>
        </ScrollViewer>
      </TabItem>
    </TabControl>
  </DockPanel>
</Window>
'@

[xml]$leftoverXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="Phần sót lại sau khi gỡ" Width="1100" Height="600" WindowStartupLocation="CenterOwner" Background="#F3F5F9" FontFamily="Segoe UI" FontSize="13">
  <DockPanel Margin="16">
    <TextBlock DockPanel.Dock="Top" TextWrapping="Wrap" Foreground="#334155" Margin="0,0,0,10">
      Mục độ tin cậy <Run FontWeight="SemiBold" Foreground="#15803D">Cao</Run> được chọn sẵn. Hãy xem kỹ mục <Run FontWeight="SemiBold" Foreground="#B45309">Trung bình</Run> và <Run FontWeight="SemiBold" Foreground="#B91C1C">Thấp</Run> trước khi chọn.
      File và thư mục được chuyển vào Thùng rác; registry, dịch vụ và tác vụ được sao lưu trước khi xóa.
    </TextBlock>
    <StackPanel DockPanel.Dock="Bottom" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,12,0,0">
      <TextBlock Name="LoSummary" VerticalAlignment="Center" Margin="0,0,16,0" Foreground="#64748B"/>
      <Button Name="LoSelectHigh" Content="Chỉ chọn mục Cao" Padding="14,7" Margin="0,0,8,0"/>
      <Button Name="LoDelete" Content="Xóa mục đã chọn" Padding="14,7" Margin="0,0,8,0" Background="#DC2626" Foreground="White" FontWeight="SemiBold"/>
      <Button Name="LoClose" Content="Đóng" Padding="14,7"/>
    </StackPanel>
    <DataGrid Name="LoGrid" AutoGenerateColumns="False" CanUserAddRows="False" IsReadOnly="True" HeadersVisibility="Column" GridLinesVisibility="Horizontal"
              HorizontalGridLinesBrush="#EEF2F7" Background="White" RowHeight="28">
      <DataGrid.Columns>
        <DataGridTemplateColumn Width="40">
          <DataGridTemplateColumn.CellTemplate><DataTemplate><CheckBox IsChecked="{Binding Selected, UpdateSourceTrigger=PropertyChanged}" HorizontalAlignment="Center" VerticalAlignment="Center"/></DataTemplate></DataGridTemplateColumn.CellTemplate>
        </DataGridTemplateColumn>
        <DataGridTextColumn Header="Tin cậy" Binding="{Binding Group}" Width="90"/>
        <DataGridTextColumn Header="Loại" Binding="{Binding Kind}" Width="85"/>
        <DataGridTextColumn Header="Đường dẫn" Binding="{Binding Path}" Width="2*"/>
        <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="90"/>
        <DataGridTextColumn Header="Lý do" Binding="{Binding Description}" Width="*"/>
        <DataGridTextColumn Header="Ứng dụng" Binding="{Binding Publisher}" Width="140"/>
        <DataGridTextColumn Header="Kết quả" Binding="{Binding Status}" Width="90"/>
      </DataGrid.Columns>
    </DataGrid>
  </DockPanel>
</Window>
'@

[xml]$scheduleXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="Lên lịch dọn rác tự động" Width="580" SizeToContent="Height" WindowStartupLocation="CenterOwner" ResizeMode="NoResize"
        Background="#F3F5F9" FontFamily="Segoe UI" FontSize="13">
  <StackPanel Margin="20">
    <TextBlock Name="SchStatus" TextWrapping="Wrap" FontWeight="SemiBold" Foreground="#0F172A" Margin="0,0,0,14"/>
    <Grid>
      <Grid.ColumnDefinitions><ColumnDefinition Width="110"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
      <Grid.RowDefinitions><RowDefinition/><RowDefinition/><RowDefinition/></Grid.RowDefinitions>
      <TextBlock Text="Tần suất:" VerticalAlignment="Center" Margin="0,0,0,8"/>
      <ComboBox Name="SchFreq" Grid.Column="1" Margin="0,0,0,8" Padding="6,4"/>
      <TextBlock Text="Vào ngày:" Grid.Row="1" VerticalAlignment="Center" Margin="0,0,0,8"/>
      <ComboBox Name="SchDay" Grid.Row="1" Grid.Column="1" Margin="0,0,0,8" Padding="6,4"/>
      <TextBlock Text="Lúc (giờ:phút):" Grid.Row="2" VerticalAlignment="Center"/>
      <TextBox Name="SchTime" Grid.Row="2" Grid.Column="1" Width="80" HorizontalAlignment="Left" Padding="6,4" Text="12:00"/>
    </Grid>
    <TextBlock Name="SchItems" TextWrapping="Wrap" Foreground="#334155" Margin="0,14,0,0"/>
    <TextBlock TextWrapping="Wrap" Foreground="#64748B" Margin="0,10,0,0"
               Text="Lịch dùng các mục đang được tick ở tab Dọn rác. Tác vụ chỉ chạy khi bạn đang đăng nhập; nếu máy tắt đúng giờ hẹn, nó sẽ chạy bù khi bật máy. Ứng dụng đang mở (trình duyệt…) sẽ được bỏ qua lần đó. Bản chạy tự động được chép vào C:\Program Files\LAWindows để phần mềm khác không sửa được; khi cập nhật LAWindows, hãy bấm Lưu lịch lại."/>
    <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,18,0,0">
      <Button Name="SchSave" Content="Lưu lịch" Padding="14,6" Margin="0,0,8,0" Background="#2563EB" Foreground="White" FontWeight="SemiBold"/>
      <Button Name="SchRunNow" Content="Chạy ngay" Padding="14,6" Margin="0,0,8,0"/>
      <Button Name="SchDelete" Content="Xóa lịch" Padding="14,6" Margin="0,0,8,0"/>
      <Button Name="SchClose" Content="Đóng" Padding="14,6"/>
    </StackPanel>
  </StackPanel>
</Window>
'@

try { $window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml)) }
catch { [System.Windows.MessageBox]::Show("Không mở được giao diện LAWindows:`n" + $_.Exception.Message, 'LAWindows', 'OK', 'Error') | Out-Null; exit 1 }
$ui = @{}
foreach ($node in $xaml.SelectNodes('//*[@Name]')) { $ui[$node.Name] = $window.FindName($node.Name) }

# Vua man hinh nho (vd laptop 1366x768)
$wa = [System.Windows.SystemParameters]::WorkArea
$window.Width = [Math]::Min($window.Width, $wa.Width - 16); $window.Height = [Math]::Min($window.Height, $wa.Height - 16)
$window.MinWidth = [Math]::Min($window.MinWidth, $wa.Width - 16); $window.MinHeight = [Math]::Min($window.MinHeight, $wa.Height - 16)
# Bieu tuong: doc het vao bo nho de khong giu file mo (giu file thi tu cap nhat khong ghi de duoc)
$icoPath = Join-Path $here 'data\LAWindows.ico'
if (Test-Path -LiteralPath $icoPath) {
    try {
        $ms = New-Object IO.MemoryStream (, [IO.File]::ReadAllBytes($icoPath))
        $window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create($ms, 'None', 'OnLoad')
    } catch {}
}
$ui.SubTitle.Text = "Dọn rác • Gỡ ứng dụng sạch • Tối ưu Windows 10/11 • v$(Get-TWVersion)"
$ui.AboutVersion.Text = "Phiên bản $(Get-TWVersion) · Windows 10/11 · Phát triển bởi Linh Anh Digital"
# Logo: doc vao bo nho (OnLoad) de khong khoa file khi tu cap nhat thay thu muc data
$logoPath = Join-Path $here 'data\logo.png'
if (Test-Path -LiteralPath $logoPath) {
    try {
        $bi = New-Object System.Windows.Media.Imaging.BitmapImage
        $bi.BeginInit(); $bi.CacheOption = 'OnLoad'; $bi.UriSource = [Uri]$logoPath; $bi.EndInit(); $bi.Freeze()
        foreach ($n in 'HeaderLogo', 'AboutLogo', 'CreatorLogo') { $ui[$n].Source = $bi }
    } catch {}
}
# Moi Hyperlink trong cua so: mo bang trinh duyet / ung dung mac dinh
$window.AddHandler([System.Windows.Documents.Hyperlink]::RequestNavigateEvent, [System.Windows.Navigation.RequestNavigateEventHandler] {
    param($s, $e)
    $u = $e.Uri.AbsoluteUri
    if ($u -match '^(https://|mailto:)') { try { Start-Process $u } catch {} }
    $e.Handled = $true
})

if ($LoadOnly) { return }  # dung cho kiem thu: chi nap giao dien

# ================= Ha tang giao dien =================
$script:Busy = $false
$script:PumpWatch = [Diagnostics.Stopwatch]::StartNew()
$script:TWPumpHandler = {
    if ($script:PumpWatch.ElapsedMilliseconds -lt 40) { return }
    $script:PumpWatch.Restart()
    $frame = New-Object System.Windows.Threading.DispatcherFrame
    $cb = [System.Windows.Threading.DispatcherOperationCallback] { param($f) $f.Continue = $false; return $null }
    [void][System.Windows.Threading.Dispatcher]::CurrentDispatcher.BeginInvoke([System.Windows.Threading.DispatcherPriority]::Background, $cb, $frame)
    [System.Windows.Threading.Dispatcher]::PushFrame($frame)
}
$script:TWLogHandler = {
    param($line, $level)
    $ui.LogBox.AppendText($line + [Environment]::NewLine)
    $ui.LogBox.ScrollToEnd()
}
$script:TWProgressHandler = {
    param($text, $percent)
    if ($text) { $ui.StatusText.Text = $text }
    if ($percent -ge 0) { $ui.Progress.IsIndeterminate = $false; $ui.Progress.Value = [Math]::Min(100, $percent) } else { $ui.Progress.IsIndeterminate = $true }
}

function Start-Busy([string]$Text) {
    $script:Busy = $true; $script:TWCancel = $false
    $ui.Tabs.IsEnabled = $false; $ui.CancelButton.IsEnabled = $true
    $ui.Progress.Visibility = 'Visible'; $ui.Progress.IsIndeterminate = $true
    $ui.StatusText.Text = $Text
    $script:PumpWatch.Restart(); & $script:TWPumpHandler
}
function Stop-Busy([string]$Text = 'Sẵn sàng') {
    $script:Busy = $false
    $ui.Tabs.IsEnabled = $true; $ui.CancelButton.IsEnabled = $false
    $ui.Progress.Visibility = 'Collapsed'
    $ui.StatusText.Text = $Text
}
function Show-Msg([string]$Text, [string]$Buttons = 'OK', [string]$Icon = 'Information', $Owner = $window) {
    return [System.Windows.MessageBox]::Show($Owner, $Text, 'LAWindows', $Buttons, $Icon)
}
if ($RenderTo) {
    # Che do kiem thu: khong mo hop thoai (se chan tien trinh), chi ghi nhat ky va tra loi 'No'.
    function Show-Msg([string]$Text, [string]$Buttons = 'OK', [string]$Icon = 'Information', $Owner = $null) { Write-TWLog "[HỘP THOẠI] $Text" 'WARN'; return 'No' }
}
function Confirm-Action([string]$Text) { return ((Show-Msg $Text 'YesNo' 'Warning') -eq 'Yes') }

# Chay mot thao tac co bat loi, luon tra lai trang thai giao dien.
function Invoke-UI([scriptblock]$Action) {
    if ($script:Busy) { return }
    try { & $Action }
    catch {
        Write-TWLog ("Lỗi: " + $_.Exception.Message + ' @ ' + $_.InvocationInfo.ScriptLineNumber) 'ERROR'
        [void](Show-Msg ("Đã xảy ra lỗi:`n" + $_.Exception.Message) 'OK' 'Error')
    } finally { if ($script:Busy) { Stop-Busy } }
}

function New-Row { return (New-Object LAWindows.TWRow) }
function New-Collection { return , (New-Object System.Collections.ObjectModel.ObservableCollection[object]) }
function Get-Checked($Collection) { return @($Collection | Where-Object { $_.Selected }) }

# Neu khong tick o nao thi dung cac dong dang boi den.
function Get-Targets($Grid, $Collection) {
    $c = Get-Checked $Collection
    if ($c.Count -gt 0) { return $c }
    return @($Grid.SelectedItems | ForEach-Object { $_ })
}

function Format-List([object[]]$Names, [int]$Max = 12) {
    $lines = @($Names | Select-Object -First $Max | ForEach-Object { '  • ' + $_ })
    if ($Names.Count -gt $Max) { $lines += "  … và $($Names.Count - $Max) mục khác" }
    return ($lines -join "`n")
}

$ui.CancelButton.Add_Click({ $script:TWCancel = $true; $ui.StatusText.Text = 'Đang dừng…' })
$window.Add_Closing({ param($s, $e) if ($script:Busy) { $e.Cancel = $true; $script:TWCancel = $true; $ui.StatusText.Text = 'Đang dừng thao tác, vui lòng chờ rồi đóng lại.' } })

$ui.SysInfo.Text = Get-TWWindowsCaption
$ui.AdminInfo.Text = if (Test-TWAdmin) { 'Đang chạy với quyền Administrator' } else { 'KHÔNG có quyền Administrator – một số chức năng bị khóa' }

# ================= Don rac =================
$script:CleanerRows = New-Collection
foreach ($d in (Get-TWCleanerDefinitions)) {
    $r = New-Row; $r.Name = $d.name; $r.Group = $d.group; $r.Description = $d.desc; $r.Selected = [bool]$d.default; $r.Tag = $d; $r.Status = 'Chưa quét'
    $script:CleanerRows.Add($r)
}
$ui.CleanerGrid.ItemsSource = $script:CleanerRows

function Invoke-CleanerScanRows($Rows) {
    $total = [long]0; $i = 0
    foreach ($r in $Rows) {
        $i++
        if ($script:TWCancel) { break }
        Set-TWProgress "Đang quét: $($r.Name)" ($i / $Rows.Count * 100)
        $scan = Invoke-TWCleanerScan $r.Tag
        $r.Tag2 = $scan; $r.Size = $scan.Bytes; $r.HasSize = $true; $r.Count = $scan.Count
        $r.Status = if ($scan.Note) { $scan.Note } elseif ($scan.Count -eq 0 -and $scan.Bytes -eq 0) { 'Sạch' } else { 'Đã quét – sẵn sàng dọn' }
        $total += $scan.Bytes
    }
    return $total
}

$ui.CleanScanBtn.Add_Click({ Invoke-UI {
    $rows = Get-Checked $script:CleanerRows
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn ít nhất một mục.'); return }
    Start-Busy 'Đang quét…'
    $total = Invoke-CleanerScanRows $rows
    $ui.CleanSummary.Text = "Có thể giải phóng khoảng $(Format-TWSize $total)"
    Write-TWLog "Quét xong: có thể giải phóng $(Format-TWSize $total)"
} })

$ui.CleanRunBtn.Add_Click({ Invoke-UI {
    $rows = Get-Checked $script:CleanerRows
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn ít nhất một mục.'); return }
    $notScanned = @($rows | Where-Object { -not $_.Tag2 })
    if ($notScanned) { Start-Busy 'Đang quét trước khi dọn…'; [void](Invoke-CleanerScanRows $notScanned); Stop-Busy }
    $sum = [long]0; foreach ($r in $rows) { $sum += $r.Size }
    $msg = "Sẽ xóa vĩnh viễn khoảng $(Format-TWSize $sum) trong các mục:`n" + (Format-List @($rows | ForEach-Object { $_.Name })) + "`n`nFile bộ đệm/tạm sẽ không vào Thùng rác. Tiếp tục?"
    if (-not (Confirm-Action $msg)) { return }
    Start-Busy 'Đang dọn dẹp…'
    $freed = [long]0; $i = 0
    foreach ($r in $rows) {
        $i++
        if ($script:TWCancel) { break }
        Set-TWProgress "Đang dọn: $($r.Name)" ($i / $rows.Count * 100)
        $res = Invoke-TWCleanerClean $r.Tag $r.Tag2
        $freed += $res.Freed
        $r.Status = if ($res.Skipped) { $res.Note } else { "Đã dọn $(Format-TWSize $res.Freed)" + $(if ($res.Note) { " – $($res.Note)" } else { '' }) }
        $r.Tag2 = $null; $r.Size = [Math]::Max(0, $r.Size - $res.Freed)
    }
    $ui.CleanSummary.Text = "Đã giải phóng $(Format-TWSize $freed)"
    Write-TWLog "Dọn rác xong: giải phóng $(Format-TWSize $freed)" 'OK'
    Stop-Busy "Đã giải phóng $(Format-TWSize $freed)"
} })
$ui.CleanDefaultBtn.Add_Click({ foreach ($r in $script:CleanerRows) { $r.Selected = [bool]$r.Tag.default } })
$ui.CleanAllBtn.Add_Click({ foreach ($r in $script:CleanerRows) { $r.Selected = $true } })
$ui.CleanNoneBtn.Add_Click({ foreach ($r in $script:CleanerRows) { $r.Selected = $false } })

# ================= Go ung dung =================
$script:AppRows = New-Collection
$script:AllApps = @()
$script:AppView = [System.Windows.Data.CollectionViewSource]::GetDefaultView($script:AppRows)
$script:AppView.Filter = [Predicate[object]] {
    param($row)
    $q = $ui.AppSearch.Text
    if ([string]::IsNullOrWhiteSpace($q)) { return $true }
    $q = [Management.Automation.WildcardPattern]::Escape($q)   # go '[' khong bi loi
    return ($row.Name -like "*$q*" -or $row.Publisher -like "*$q*")
}
$ui.AppGrid.ItemsSource = $script:AppView
$ui.AppSearch.Add_TextChanged({ $script:AppView.Refresh(); $ui.AppCount.Text = "$($ui.AppGrid.Items.Count) / $($script:AppRows.Count) ứng dụng" })

function Update-AppList {
    Start-Busy 'Đang đọc danh sách ứng dụng…'
    $apps = Get-TWInstalledApps -IncludeSystem:([bool]$ui.ShowSystem.IsChecked) -IncludeStore:([bool]$ui.ShowStore.IsChecked)
    $script:AllApps = @($apps | ForEach-Object { $_ })
    $script:AppRows.Clear()
    foreach ($a in ($script:AllApps | Sort-Object Name)) {
        $r = New-Row
        $r.Name = $a.Name; $r.Publisher = $a.Publisher; $r.Version = $a.Version; $r.Kind = $a.InstallerType
        if ($a.SizeBytes -gt 0) { $r.Size = [long]$a.SizeBytes; $r.HasSize = $true }
        $r.Extra = if ($a.InstallDate) { $a.InstallDate.ToString('dd/MM/yyyy') } else { '' }
        $r.Status = $a.FriendlyNote
        $r.Path = if ($a.InstallLocation) { "Thư mục: $($a.InstallLocation)    |    Gỡ: $($a.UninstallString)" } else { "Gỡ: $($a.UninstallString)$($a.PackageFullName)" }
        $r.Tag = $a
        $script:AppRows.Add($r)
    }
    $ui.AppCount.Text = "$($ui.AppGrid.Items.Count) / $($script:AppRows.Count) ứng dụng"
    if (Get-Command Update-InstallRows -ErrorAction SilentlyContinue) { Update-InstallRows }
    Stop-Busy
}

function Show-LeftoverDialog($Items) {
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $leftoverXaml))
    $dlg.Owner = $window
    $grid = $dlg.FindName('LoGrid'); $summary = $dlg.FindName('LoSummary')
    $rows = New-Collection
    foreach ($it in $Items) {
        $r = New-Row
        $r.Selected = [bool]$it.Selected; $r.Group = $it.Level; $r.Kind = $it.Type; $r.Path = $it.Path; $r.Description = $it.Reason; $r.Publisher = $it.AppName
        if ($it.Size -ge 0) { $r.Size = [long]$it.Size; $r.HasSize = $true }
        $r.Tag = $it
        $rows.Add($r)
    }
    $grid.ItemsSource = $rows
    $summary.Text = "$($rows.Count) mục tìm thấy"
    $dlg.FindName('LoClose').Add_Click({ $dlg.Close() })
    $dlg.FindName('LoSelectHigh').Add_Click({ foreach ($r in $rows) { $r.Selected = ($r.Group -eq 'Cao') } })
    $dlg.FindName('LoDelete').Add_Click({
        $sel = @($rows | Where-Object { $_.Selected -and $_.Status -ne 'Đã xóa' })
        if (-not $sel) { [void](Show-Msg 'Chưa chọn mục nào.' 'OK' 'Information' $dlg); return }
        $risky = @($sel | Where-Object { $_.Group -ne 'Cao' })
        $msg = "Xóa $($sel.Count) mục đã chọn?"
        if ($risky) { $msg += "`n`nTrong đó có $($risky.Count) mục độ tin cậy Trung bình/Thấp:`n" + (Format-List @($risky | ForEach-Object { $_.Path }) 8) }
        if ((Show-Msg $msg 'YesNo' 'Warning' $dlg) -ne 'Yes') { return }
        $ok = 0
        foreach ($r in $sel) {
            Invoke-TWPump
            if (Remove-TWLeftover $r.Tag) { $r.Status = 'Đã xóa'; $r.Selected = $false; $ok++ } else { $r.Status = 'Lỗi' }
        }
        $summary.Text = "Đã xóa $ok / $($sel.Count) mục"
    })
    [void]$dlg.ShowDialog()
}

$ui.AppRefreshBtn.Add_Click({ Invoke-UI { Update-AppList } })
$ui.ShowStore.Add_Click({ Invoke-UI { Update-AppList } })
$ui.ShowSystem.Add_Click({ Invoke-UI { Update-AppList } })
$ui.AppNoneBtn.Add_Click({ foreach ($r in $script:AppRows) { $r.Selected = $false } })
$ui.AppBloatBtn.Add_Click({ Invoke-UI {
    if (-not $ui.ShowStore.IsChecked) { $ui.ShowStore.IsChecked = $true; Update-AppList }
    $n = 0
    foreach ($r in $script:AppRows) { if ($r.Tag.Bloat -and -not $r.Tag.Protected) { $r.Selected = $true; $n++ } }
    $ui.AppSearch.Text = ''
    [void](Show-Msg "Đã chọn $n ứng dụng cài sẵn ít dùng (cột Ghi chú: 'Gợi ý gỡ').`nHãy xem lại danh sách trước khi bấm 'Gỡ ứng dụng đã chọn'.")
} })

$ui.AppUninstallBtn.Add_Click({ Invoke-UI {
    $rows = Get-Targets $ui.AppGrid $script:AppRows
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn ứng dụng cần gỡ.'); return }
    $blocked = @($rows | Where-Object { $_.Tag.Protected })
    $rows = @($rows | Where-Object { -not $_.Tag.Protected })
    if ($blocked) { [void](Show-Msg ("Bỏ qua ứng dụng hệ thống được bảo vệ:`n" + (Format-List @($blocked | ForEach-Object { $_.Name })))) }
    if (-not $rows) { return }
    $quiet = [bool]$ui.OptQuiet.IsChecked
    $msg = "Gỡ $($rows.Count) ứng dụng:`n" + (Format-List @($rows | ForEach-Object { $_.Name })) + "`n`n" +
        $(if ($quiet) { 'Chế độ im lặng: trình gỡ nào hỗ trợ sẽ chạy không cần bấm; trình gỡ khác vẫn hiện cửa sổ như bình thường.' } else { 'Mỗi trình gỡ sẽ hiện cửa sổ của nó.' }) +
        "`n`nTiếp tục?"
    if (-not (Confirm-Action $msg)) { return }

    Start-Busy 'Chuẩn bị gỡ…'
    if ($ui.OptRestore.IsChecked) {
        Set-TWProgress 'Đang tạo điểm khôi phục (có thể mất 1 phút)…'
        if (-not (New-TWRestorePoint 'LAWindows - trước khi gỡ ứng dụng')) {
            if ((Show-Msg "Không tạo được điểm khôi phục (System Protection có thể đang tắt).`nVẫn tiếp tục gỡ?" 'YesNo' 'Warning') -ne 'Yes') { return }
        }
    }
    $done = New-Object System.Collections.Generic.List[object]
    $i = 0
    foreach ($r in $rows) {
        $i++
        if ($script:TWCancel) { break }
        Set-TWProgress "Đang gỡ ($i/$($rows.Count)): $($r.Name) – nếu trình gỡ hiện cửa sổ, hãy làm theo hướng dẫn" ($i / $rows.Count * 100)
        $r.Status = 'Đang gỡ…'
        $res = Uninstall-TWApp -App $r.Tag -Quiet $quiet -AllUsers:([bool]$ui.OptAllUsers.IsChecked)
        $r.Status = $res.Message
        # Chi quet phan sot khi muc go cai dat da bien mat (trinh go NSIS thoat 0 ngay ca khi bi huy)
        if ($res.Success) { $done.Add($r.Tag) }
    }
    $leftovers = @()
    if ($ui.OptLeftover.IsChecked -and $done.Count -gt 0) {
        Set-TWProgress 'Đang đọc lại danh sách ứng dụng còn lại…'
        $remaining = @((Get-TWInstalledApps -IncludeSystem) | ForEach-Object { $_ })
        foreach ($app in @($done | Where-Object { $_.Kind -eq 'Win32' })) {
            if ($script:TWCancel) { break }
            $leftovers += @(Find-TWLeftovers $app $remaining)
        }
    }
    Stop-Busy "Đã gỡ $($done.Count)/$($rows.Count) ứng dụng"
    if ($leftovers.Count -gt 0) { Show-LeftoverDialog $leftovers }
    elseif ($ui.OptLeftover.IsChecked -and $done.Count -gt 0) { [void](Show-Msg 'Không tìm thấy phần sót lại nào.') }
    Update-AppList
} })

$ui.AppLeftoverBtn.Add_Click({ Invoke-UI {
    $rows = @(Get-Targets $ui.AppGrid $script:AppRows | Where-Object { $_.Tag.Kind -eq 'Win32' })
    if (-not $rows) { [void](Show-Msg "Chọn một hoặc nhiều ứng dụng (không phải Store).`nThường dùng cho mục 'Thiếu trình gỡ (mục hỏng)' hoặc ứng dụng gỡ chưa sạch."); return }
    $installed = @($rows | Where-Object { -not $_.Tag.Orphaned })
    if ($installed) {
        $m = "Các ứng dụng sau vẫn đang được cài và có trình gỡ:`n" + (Format-List @($installed | ForEach-Object { $_.Name })) +
            "`n`nQuét phần sót lúc này sẽ liệt kê cả file đang dùng của ứng dụng. Nên dùng 'Gỡ ứng dụng đã chọn' trước.`nVẫn quét?"
        if (-not (Confirm-Action $m)) { return }
    }
    Start-Busy 'Đang quét phần sót…'
    $items = @()
    # Luon so voi danh sach day du (ke ca thanh phan he thong) de khong nham thu muc dung chung
    $allApps = @((Get-TWInstalledApps -IncludeSystem) | ForEach-Object { $_ })
    foreach ($r in $rows) {
        $others = @($allApps | Where-Object { $_.RegistryPath -ne $r.Tag.RegistryPath })
        $items += @(Find-TWLeftovers $r.Tag $others)
    }
    Stop-Busy
    if ($items.Count) { Show-LeftoverDialog $items; Update-AppList } else { [void](Show-Msg 'Không tìm thấy phần sót nào.') }
} })

# ================= Khoi dong =================
$script:StartupRows = New-Collection
$ui.StartupGrid.ItemsSource = $script:StartupRows
function Update-StartupList {
    $script:StartupRows.Clear()
    foreach ($s in (Get-TWStartupItems)) {
        $r = New-Row; $r.Name = $s.Name; $r.Group = $s.Source; $r.Path = $s.Command; $r.Tag = $s
        $r.Status = if ($s.Broken) { 'Hỏng (file không còn)' } elseif ($s.Enabled) { 'Đang bật' } else { 'Đã tắt' }
        $script:StartupRows.Add($r)
    }
}
function Set-StartupRows([bool]$Enabled) {
    $rows = Get-Targets $ui.StartupGrid $script:StartupRows
    if (-not $rows) { [void](Show-Msg 'Hãy chọn mục khởi động.'); return }
    foreach ($r in $rows) { [void](Set-TWStartupEnabled $r.Tag $Enabled) }
    Update-StartupList
}
$ui.StartDisableBtn.Add_Click({ Invoke-UI { Set-StartupRows $false } })
$ui.StartEnableBtn.Add_Click({ Invoke-UI { Set-StartupRows $true } })
$ui.StartRefreshBtn.Add_Click({ Invoke-UI { Update-StartupList } })
$ui.StartDeleteBtn.Add_Click({ Invoke-UI {
    $rows = Get-Targets $ui.StartupGrid $script:StartupRows
    if (-not $rows) { [void](Show-Msg 'Hãy chọn mục khởi động.'); return }
    if (-not (Confirm-Action ("Xóa hẳn các mục khởi động sau? (registry được sao lưu, lối tắt vào Thùng rác)`n" + (Format-List @($rows | ForEach-Object { $_.Name }))))) { return }
    foreach ($r in $rows) { [void](Remove-TWStartupItem $r.Tag) }
    Update-StartupList
} })
$ui.StartOpenBtn.Add_Click({ Invoke-UI {
    $r = $ui.StartupGrid.SelectedItem
    if (-not $r) { $r = (Get-Checked $script:StartupRows | Select-Object -First 1) }
    if ($r -and $r.Tag.FilePath -and (Test-Path -LiteralPath $r.Tag.FilePath)) { Start-Process explorer.exe "/select,`"$($r.Tag.FilePath)`"" }
    else { [void](Show-Msg 'Không tìm thấy file của mục này.') }
} })

# ================= Toi uu =================
$script:TweakRows = New-Collection
$ui.TweakGrid.ItemsSource = $script:TweakRows
foreach ($t in (Get-TWTweakDefinitions)) {
    $r = New-Row; $r.Name = $t.name; $r.Group = $t.group; $r.Description = $t.desc; $r.Tag = $t
    $r.Extra = if ($t.recommended) { '★' } else { '' }
    $script:TweakRows.Add($r)
}
function Update-TweakStatus { foreach ($r in $script:TweakRows) { $r.Status = Get-TWTweakStatus $r.Tag } }

function Invoke-TweakRows([bool]$Apply) {
    $rows = Get-Checked $script:TweakRows
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn tinh chỉnh.'); return }
    $verb = if ($Apply) { 'Áp dụng' } else { 'Hoàn tác' }
    if (-not (Confirm-Action ("$verb $($rows.Count) tinh chỉnh:`n" + (Format-List @($rows | ForEach-Object { $_.Name }) 15) + "`n`nTiếp tục?"))) { return }
    Start-Busy "Đang $($verb.ToLower())…"
    if ($Apply -and $ui.TweakRestore.IsChecked) {
        Set-TWProgress 'Đang tạo điểm khôi phục (có thể mất 1 phút)…'
        if (-not (New-TWRestorePoint 'LAWindows - trước khi tối ưu')) {
            if ((Show-Msg "Không tạo được điểm khôi phục (System Protection có thể đang tắt).`nTinh chỉnh vẫn hoàn tác được trong LAWindows. Tiếp tục?" 'YesNo' 'Warning') -ne 'Yes') { return }
        }
    }
    $needExplorer = $false; $needSignout = $false; $fail = 0
    foreach ($r in $rows) {
        Set-TWProgress "$($verb): $($r.Name)"
        $ok = if ($Apply) { Invoke-TWTweakApply $r.Tag } else { Invoke-TWTweakRevert $r.Tag }
        if (-not $ok) { $fail++ }
        $r.Status = Get-TWTweakStatus $r.Tag
        if ($r.Tag.restartExplorer) { $needExplorer = $true }
        if ($r.Tag.signout) { $needSignout = $true }
    }
    Stop-Busy "$verb xong $($rows.Count - $fail)/$($rows.Count) tinh chỉnh"
    if ($fail) { [void](Show-Msg "$fail tinh chỉnh gặp lỗi – xem tab Nhật ký." 'OK' 'Warning') }
    if ($needExplorer -and (Confirm-Action 'Một số thay đổi cần khởi động lại File Explorer (thanh tác vụ sẽ nháy trong giây lát). Làm ngay?')) { Restart-TWExplorer }
    if ($needSignout) { [void](Show-Msg 'Một số thay đổi (hiệu ứng) có tác dụng sau khi đăng xuất và đăng nhập lại.') }
}
$ui.TweakRecBtn.Add_Click({ foreach ($r in $script:TweakRows) { $r.Selected = [bool]$r.Tag.recommended -and $r.Status -ne 'Đã áp dụng' } })
$ui.TweakLowBtn.Add_Click({ foreach ($r in $script:TweakRows) { $r.Selected = [bool]$r.Tag.lowend -and $r.Status -ne 'Đã áp dụng' } })
$ui.TweakNoneBtn.Add_Click({ foreach ($r in $script:TweakRows) { $r.Selected = $false } })
$ui.TweakApplyBtn.Add_Click({ Invoke-UI { Invoke-TweakRows $true } })
$ui.TweakRevertBtn.Add_Click({ Invoke-UI { Invoke-TweakRows $false } })
$ui.TweakRefreshBtn.Add_Click({ Invoke-UI { Update-TweakStatus } })

# ================= Dung luong =================
$script:DiskRows = New-Collection
$ui.DiskGrid.ItemsSource = $script:DiskRows
$ui.DiskPath.Text = $env:USERPROFILE
function Invoke-DiskScan {
    $path = $ui.DiskPath.Text.Trim()
    if (-not (Test-Path -LiteralPath $path -PathType Container)) { [void](Show-Msg 'Thư mục không tồn tại.'); return }
    Start-Busy "Đang phân tích $path…"
    $items = Get-TWFolderBreakdown -Path $path
    $total = [long]0; foreach ($it in $items) { $total += $it.Bytes }
    $script:DiskRows.Clear()
    foreach ($it in $items) {
        $r = New-Row; $r.Name = $(if ($it.IsDir) { '📁 ' + $it.Name } else { $it.Name }); $r.Path = $it.Path; $r.Size = $it.Bytes; $r.HasSize = $true; $r.Count = $it.Count
        $pct = if ($total -gt 0) { 100.0 * $it.Bytes / $total } else { 0 }
        $r.Version = [string][Math]::Round($pct, 1); $r.Extra = ('{0:N1} %' -f $pct); $r.Status = $it.Note; $r.Tag = $it
        $script:DiskRows.Add($r)
    }
    Stop-Busy "Tổng: $(Format-TWSize $total) trong $path"
}
$ui.DiskScanBtn.Add_Click({ Invoke-UI { Invoke-DiskScan } })
$ui.DiskPath.Add_KeyDown({ param($s, $e) if ($e.Key -eq 'Return') { Invoke-UI { Invoke-DiskScan } } })
$ui.DiskUpBtn.Add_Click({ Invoke-UI { $p = Split-Path -Parent $ui.DiskPath.Text.TrimEnd('\'); if ($p) { $ui.DiskPath.Text = $(if ($p.Length -eq 2) { "$p\" } else { $p }); Invoke-DiskScan } } })
$ui.DiskBrowseBtn.Add_Click({
    $fb = New-Object System.Windows.Forms.FolderBrowserDialog
    $fb.SelectedPath = $ui.DiskPath.Text
    if ($fb.ShowDialog() -eq 'OK') { $ui.DiskPath.Text = $fb.SelectedPath; Invoke-UI { Invoke-DiskScan } }
})
$ui.DiskOpenBtn.Add_Click({ $t = $ui.DiskGrid.SelectedItem; $p = if ($t) { $t.Path } else { $ui.DiskPath.Text }; if (Test-Path -LiteralPath $p) { Start-Process explorer.exe "`"$p`"" } })
$ui.DiskGrid.Add_MouseDoubleClick({ $r = $ui.DiskGrid.SelectedItem; if ($r -and $r.Tag.IsDir) { $ui.DiskPath.Text = $r.Path; Invoke-UI { Invoke-DiskScan } } })

# ================= Bao tri =================
function Add-MaintCard([string]$Title, [string]$Desc, [object[]]$Buttons, $Panel = $ui.MaintPanel) {
    $card = New-Object System.Windows.Controls.Border; $card.Style = $window.FindResource('Card')
    $sp = New-Object System.Windows.Controls.StackPanel
    $t = New-Object System.Windows.Controls.TextBlock; $t.Text = $Title; $t.FontWeight = 'SemiBold'; $t.FontSize = 14; $t.Foreground = '#0F172A'
    $d = New-Object System.Windows.Controls.TextBlock; $d.Text = $Desc; $d.Style = $window.FindResource('Hint'); $d.Margin = '0,6,0,12'
    $bp = New-Object System.Windows.Controls.WrapPanel
    foreach ($b in $Buttons) {
        $btn = New-Object System.Windows.Controls.Button; $btn.Content = $b[0]; $btn.Margin = '0,0,8,4'
        $btn.Tag = $b[1]
        $btn.Add_Click({ param($s, $e) $act = $s.Tag; Invoke-UI $act })
        [void]$bp.Children.Add($btn)
    }
    [void]$sp.Children.Add($t); [void]$sp.Children.Add($d); [void]$sp.Children.Add($bp)
    $card.Child = $sp
    [void]$Panel.Children.Add($card)
}

Add-MaintCard 'Điểm khôi phục hệ thống' 'Tạo điểm khôi phục để quay lại trạng thái hiện tại nếu có sự cố. Mở System Restore để khôi phục.' @(
    @('Tạo điểm khôi phục', { Start-Busy 'Đang tạo điểm khôi phục…'; $ok = New-TWRestorePoint 'LAWindows - thủ công'; Stop-Busy; [void](Show-Msg $(if ($ok) { 'Đã tạo điểm khôi phục.' } else { 'Không tạo được. Hãy bật System Protection cho ổ C: (sysdm.cpl → System Protection).' })) }),
    @('Mở System Restore', { Start-Process rstrui.exe })
)

Add-MaintCard 'Sửa lỗi file hệ thống' 'Chạy DISM /RestoreHealth rồi SFC /scannow trong cửa sổ riêng. Mất 10–30 phút; nên chạy khi máy hay lỗi lặt vặt.' @(
    , @('Chạy kiểm tra & sửa', { Start-TWConsole 'LAWindows - DISM & SFC' 'DISM /Online /Cleanup-Image /RestoreHealth & sfc /scannow' })
)
Add-MaintCard 'Dọn kho thành phần WinSxS' 'Xóa các bản cập nhật Windows cũ đã bị thay thế (DISM StartComponentCleanup). An toàn, có thể giải phóng vài GB. Sau đó không gỡ được các bản cập nhật cũ.' @(
    , @('Dọn WinSxS', { if (Confirm-Action 'Dọn WinSxS mất 5–15 phút và không gỡ được các bản cập nhật cũ sau đó. Tiếp tục?') { Start-TWConsole 'LAWindows - WinSxS' 'DISM /Online /Cleanup-Image /AnalyzeComponentStore & DISM /Online /Cleanup-Image /StartComponentCleanup' } })
)
Add-MaintCard 'Windows.old và file cài đặt cũ' 'Dùng Disk Cleanup của Windows để xóa bản Windows cũ sau khi nâng cấp (có thể tới 20 GB). Chọn "Clean up system files".' @(
    , @('Mở Disk Cleanup', { Start-Process cleanmgr.exe '/d C:' })
)
Add-MaintCard 'Mạng' 'Xóa bộ nhớ đệm DNS khi web không vào được hoặc vào nhầm địa chỉ cũ.' @(
    , @('Xóa cache DNS', { $o = (& ipconfig.exe /flushdns) -join ' '; Write-TWLog "ipconfig /flushdns: $o" 'OK'; [void](Show-Msg 'Đã xóa bộ nhớ đệm DNS.') })
)
Add-MaintCard 'File Explorer' 'Khởi động lại File Explorer và thanh tác vụ khi bị treo hoặc sau khi tinh chỉnh giao diện.' @(
    , @('Khởi động lại Explorer', { Restart-TWExplorer })
)
Add-MaintCard 'Sao lưu & nhật ký của LAWindows' 'Mọi khóa registry bị xóa đều được xuất file .reg ở đây. Nhấp đúp file .reg để khôi phục.' @(
    , @('Mở thư mục', { Start-Process explorer.exe "`"$script:TWDataDir`"" })
)

# ================= Cai phan mem =================
$script:InstRows = New-Collection
$script:InstView = [System.Windows.Data.CollectionViewSource]::GetDefaultView($script:InstRows)
$script:InstView.Filter = [Predicate[object]] {
    param($row)
    $q = $ui.InstSearch.Text
    if ([string]::IsNullOrWhiteSpace($q)) { return $true }
    $q = [Management.Automation.WildcardPattern]::Escape($q)
    return ($row.Name -like "*$q*" -or $row.Group -like "*$q*" -or $row.Description -like "*$q*")
}
$ui.InstGrid.ItemsSource = $script:InstView
$ui.InstSearch.Add_TextChanged({ $script:InstView.Refresh() })
foreach ($e in (Get-TWAppCatalog)) {
    $r = New-Row; $r.Name = $e.name; $r.Group = $e.category; $r.Description = $e.desc; $r.Tag = $e; $r.Status = ''
    $script:InstRows.Add($r)
}
$ui.InstInfo.Text = if (Get-TWWingetPath) { "winget: sẵn sàng – $($script:InstRows.Count) phần mềm trong danh mục" } else { 'Chưa có winget – hãy cài "App Installer" từ Microsoft Store' }

function Update-InstallRows {
    foreach ($r in $script:InstRows) {
        if ($r.Status -like 'Đang*') { continue }
        $r.Status = if (Test-TWCatalogInstalled $r.Tag $script:AllApps) { '✔ Đã cài' } else { 'Chưa cài' }
    }
}
$ui.InstNoneBtn.Add_Click({ foreach ($r in $script:InstRows) { $r.Selected = $false } })
$ui.InstRefreshBtn.Add_Click({ Invoke-UI { Update-AppList } })
$ui.InstRunBtn.Add_Click({ Invoke-UI {
    if (-not (Get-TWWingetPath)) { [void](Show-Msg 'Máy chưa có winget. Hãy cài "App Installer" từ Microsoft Store rồi thử lại.' 'OK' 'Warning'); return }
    $rows = Get-Checked $script:InstRows
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn phần mềm cần cài.'); return }
    $already = @($rows | Where-Object { $_.Status -eq '✔ Đã cài' })
    $rows = @($rows | Where-Object { $_.Status -ne '✔ Đã cài' })
    if (-not $rows) { [void](Show-Msg 'Các phần mềm đã chọn đều đã có trên máy.'); return }
    $msg = "Cài $($rows.Count) phần mềm bằng winget (chế độ im lặng):`n" + (Format-List @($rows | ForEach-Object { $_.Name }) 15)
    if ($already) { $msg += "`n`nBỏ qua vì đã cài: " + (($already | ForEach-Object { $_.Name }) -join ', ') }
    $msg += "`n`nLAWindows sẽ đồng ý điều khoản cấp phép của từng gói thay bạn. Tiếp tục?"
    if (-not (Confirm-Action $msg)) { return }
    Start-Busy 'Đang cài phần mềm…'
    $ok = 0; $i = 0
    foreach ($r in $rows) {
        $i++
        if ($script:TWCancel) { break }
        Set-TWProgress "Đang cài ($i/$($rows.Count)): $($r.Name) – tải về có thể mất vài phút" ($i / $rows.Count * 100)
        $r.Status = 'Đang cài…'
        $res = Install-TWWingetPackage -Id $r.Tag.id
        $r.Status = $res.Message
        if ($res.Success) { $ok++; $r.Selected = $false }
    }
    Stop-Busy "Đã cài $ok/$($rows.Count) phần mềm"
    [void](Show-Msg "Đã cài xong $ok/$($rows.Count) phần mềm. Xem cột Trạng thái và tab Nhật ký để biết chi tiết.")
} })

# ================= File trung & file lon =================
$script:DupRows = New-Collection
$ui.DupGrid.ItemsSource = $script:DupRows
$ui.DupPath.Text = $env:USERPROFILE
$script:DupAutoText = 'Tự chọn bản thừa (giữ bản cũ nhất)'
$ui.DupModeLarge.Add_Checked({ $ui.DupMinMB.Text = '100'; $ui.DupAutoBtn.IsEnabled = $false; $ui.DupAutoBtn.Content = $script:DupAutoText })
$ui.DupModeDup.Add_Checked({ $ui.DupMinMB.Text = '1'; $ui.DupAutoBtn.IsEnabled = $true; $ui.DupAutoBtn.Content = $script:DupAutoText })
$ui.DupModeProj.Add_Checked({ $ui.DupMinMB.Text = '10'; $ui.DupAutoBtn.IsEnabled = $true; $ui.DupAutoBtn.Content = "Tự chọn dự án ≥ $($script:TWStaleProjectDays) ngày không sửa" })
function Select-StaleProjects { foreach ($r in $script:DupRows) { $r.Selected = ($r.Tag.Stale -and $r.Status -ne 'Đã xóa') } }

# File chuong trinh / thu muc he thong khong bao gio tu chon: cac ung dung khac nhau hay di kem cung mot DLL.
$script:DupNoAutoExt = @('.dll', '.exe', '.sys', '.drv', '.ocx', '.cpl', '.msi', '.mui', '.cat', '.inf', '.manifest', '.node', '.pyd', '.so')
function Test-DupAutoSelectable($Row) {
    $p = [string]$Row.Tag.FullName
    if (-not $p) { return $false }
    if ($script:DupNoAutoExt -contains ([IO.Path]::GetExtension($p).ToLowerInvariant())) { return $false }
    foreach ($sys in @($env:WINDIR, $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramData)) {
        if ($sys -and (Test-TWUnder $p $sys)) { return $false }
    }
    if (Test-TWProtectedPath $p) { return $false }
    return $true
}
function Select-DupExtras {
    $groups = $script:DupRows | Where-Object { $null -ne $_.Tag2 } | Group-Object { $_.Tag2 }
    foreach ($g in $groups) {
        $ordered = @($g.Group | Sort-Object { $_.Tag.LastWriteTime })
        for ($k = 0; $k -lt $ordered.Count; $k++) {
            $ordered[$k].Selected = ($k -gt 0 -and $ordered[$k].Status -ne 'Đã xóa' -and (Test-DupAutoSelectable $ordered[$k]))
        }
    }
}

function Invoke-DupScan {
    $root = $ui.DupPath.Text.Trim()
    if (-not (Test-Path -LiteralPath $root -PathType Container)) { [void](Show-Msg 'Thư mục không tồn tại.'); return }
    $mb = 0.0
    if (-not [double]::TryParse(($ui.DupMinMB.Text -replace ',', '.'), [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$mb) -or $mb -lt 0) { [void](Show-Msg 'Kích thước tối thiểu không hợp lệ.'); return }
    $min = [long]($mb * 1MB)
    $skip = @()
    if ($ui.DupSkipSys.IsChecked) { $skip = @(Get-TWDefaultSkipPaths | Where-Object { -not (Test-TWUnder $root $_) }) }
    $script:DupRows.Clear(); $ui.DupSummary.Text = ''
    if ($ui.DupModeDup.IsChecked) {
        Start-Busy "Đang tìm file trùng trong $root…"
        $groups = Find-TWDuplicates -Roots @($root) -MinBytes $min -SkipPaths $skip
        $gi = 0; $waste = [long]0; $extra = 0
        foreach ($g in $groups) {
            $gi++
            $waste += $g.Size * ($g.Files.Count - 1); $extra += $g.Files.Count - 1
            foreach ($f in $g.Files) {
                $r = New-Row; $r.Group = "#$gi"; $r.Tag2 = $gi; $r.Name = $f.Name; $r.Path = $f.DirectoryName; $r.Size = $f.Length; $r.HasSize = $true
                $r.Extra = $f.LastWriteTime.ToString('dd/MM/yyyy HH:mm'); $r.Tag = $f
                $script:DupRows.Add($r)
            }
        }
        Select-DupExtras
        $ui.DupSummary.Text = if ($gi) { "$gi nhóm trùng, $extra bản thừa – có thể giải phóng $(Format-TWSize $waste)" } else { 'Không tìm thấy file trùng.' }
        Stop-Busy $(if ($script:TWCancel) { 'Đã dừng – kết quả chưa đầy đủ' } else { $ui.DupSummary.Text })
    } elseif ($ui.DupModeProj.IsChecked) {
        Start-Busy "Đang tìm dự án lập trình trong $root…"
        $hits = Find-TWProjectArtifacts -Root $root -SkipPaths $skip -MinBytes $min
        $total = [long]0; $staleBytes = [long]0; $stale = 0
        foreach ($h in $hits) {
            $total += $h.Bytes; if ($h.Stale) { $stale++; $staleBytes += $h.Bytes }
            $r = New-Row; $r.Group = $h.Kind; $r.Name = $h.Name; $r.Path = $h.Project; $r.Size = $h.Bytes; $r.HasSize = $true
            $r.Extra = (Format-TWIdleDays $h.IdleDays) + $h.LastWriteTime.ToString(' (dd/MM/yyyy)'); $r.Tag = $h
            $r.Description = "$($h.Kind): $($h.FullName) – $('{0:N0}' -f $h.Files) file"
            $script:DupRows.Add($r)
        }
        Select-StaleProjects
        $ui.DupSummary.Text = if ($hits.Count) { "$($hits.Count) thư mục build ($(Format-TWSize $total)); $stale dự án ≥ $($script:TWStaleProjectDays) ngày không sửa – có thể giải phóng $(Format-TWSize $staleBytes)" } else { 'Không tìm thấy thư mục build nào.' }
        Stop-Busy $(if ($script:TWCancel) { 'Đã dừng – kết quả chưa đầy đủ' } else { $ui.DupSummary.Text })
    } else {
        Start-Busy "Đang tìm file lớn trong $root…"
        $files = Find-TWLargeFiles -Roots @($root) -MinBytes $min -SkipPaths $skip
        $total = [long]0; $n = 0
        foreach ($f in $files) {
            $n++; $total += $f.Length
            $r = New-Row; $r.Group = "$n"; $r.Name = $f.Name; $r.Path = $f.DirectoryName; $r.Size = $f.Length; $r.HasSize = $true
            $r.Extra = $f.LastWriteTime.ToString('dd/MM/yyyy HH:mm'); $r.Tag = $f
            $script:DupRows.Add($r)
        }
        $ui.DupSummary.Text = if ($n) { "$n file lớn, tổng $(Format-TWSize $total)" } else { 'Không có file nào vượt ngưỡng.' }
        Stop-Busy $ui.DupSummary.Text
    }
}
$ui.DupScanBtn.Add_Click({ Invoke-UI { Invoke-DupScan } })
$ui.DupBrowseBtn.Add_Click({
    $fb = New-Object System.Windows.Forms.FolderBrowserDialog
    $fb.SelectedPath = $ui.DupPath.Text
    if ($fb.ShowDialog() -eq 'OK') { $ui.DupPath.Text = $fb.SelectedPath }
})
$ui.DupAutoBtn.Add_Click({ if ($ui.DupModeProj.IsChecked) { Select-StaleProjects } else { Select-DupExtras } })
$ui.DupNoneBtn.Add_Click({ foreach ($r in $script:DupRows) { $r.Selected = $false } })
$openDup = {
    $r = $ui.DupGrid.SelectedItem
    if (-not $r) { $r = Get-Checked $script:DupRows | Select-Object -First 1 }
    if ($r -and (Test-Path -LiteralPath $r.Tag.FullName)) { Start-Process explorer.exe "/select,`"$($r.Tag.FullName)`"" }
}
$ui.DupOpenBtn.Add_Click($openDup)
$ui.DupGrid.Add_MouseDoubleClick($openDup)
$ui.DupDeleteBtn.Add_Click({ Invoke-UI {
    $sel = @(Get-Checked $script:DupRows | Where-Object { $_.Status -ne 'Đã xóa' })
    if (-not $sel) { [void](Show-Msg 'Chưa chọn mục nào.'); return }
    # Khong cho xoa het moi ban trong mot nhom trung
    $bad = @()
    foreach ($g in @($sel | Where-Object { $null -ne $_.Tag2 } | Group-Object { $_.Tag2 })) {
        $remain = @($script:DupRows | Where-Object { $_.Tag2 -eq [int]$g.Name -and -not $_.Selected -and $_.Status -ne 'Đã xóa' })
        if ($remain.Count -eq 0) { $bad += "#$($g.Name)" }
    }
    if ($bad) { [void](Show-Msg ("Bạn đang chọn TẤT CẢ các bản trong nhóm: " + ($bad -join ', ') + "`nHãy để lại ít nhất một bản trong mỗi nhóm.") 'OK' 'Warning'); return }
    $sum = [long]0; foreach ($r in $sel) { $sum += $r.Size }
    $what = if ($sel[0].Tag.Kind) { 'thư mục build' } else { 'file' }
    if (-not (Confirm-Action "Chuyển $($sel.Count) $what ($(Format-TWSize $sum)) vào Thùng rác?`nFile quá lớn so với Thùng rác: Windows sẽ hỏi lại trước khi xóa hẳn.")) { return }
    Start-Busy 'Đang xóa…'
    $ok = 0; $freed = [long]0
    foreach ($r in $sel) {
        Set-TWProgress "Đang xóa: $($r.Name)"
        if (Remove-TWToRecycleBin -Path $r.Tag.FullName -WarnIfPermanent) { $r.Status = 'Đã xóa'; $r.Selected = $false; $ok++; $freed += $r.Size; Write-TWLog "Đã chuyển vào Thùng rác: $($r.Tag.FullName)" 'OK' }
        else { $r.Status = 'Lỗi' }
    }
    Stop-Busy "Đã xóa $ok/$($sel.Count) $what ($(Format-TWSize $freed))"
} })

# ================= Lich don tu dong =================
$script:FreqNames = [ordered]@{ 'Daily' = 'Hàng ngày'; 'Weekly' = 'Hàng tuần'; 'Biweekly' = '2 tuần một lần'; 'Monthly' = '4 tuần một lần' }
$script:DayNames = @('Chủ nhật', 'Thứ hai', 'Thứ ba', 'Thứ tư', 'Thứ năm', 'Thứ sáu', 'Thứ bảy')

function Format-ScheduleText($s) {
    $f = if ($s.Frequency -and $script:FreqNames.Contains([string]$s.Frequency)) { $script:FreqNames[[string]$s.Frequency] } else { '?' }
    $d = if ($s.Frequency -ne 'Daily' -and $s.Day) { ', ' + $script:DayNames[[int][DayOfWeek]$s.Day] } else { '' }
    return "$f$d lúc $($s.At)"
}
function Update-ScheduleInfo {
    $s = $null; try { $s = Get-TWCleanSchedule } catch {}
    $ui.ScheduleInfo.Text = if ($s) {
        $next = if ($s.NextRun) { ([datetime]$s.NextRun).ToString('dd/MM/yyyy HH:mm') } else { '—' }
        "⏰ Dọn tự động: $(Format-ScheduleText $s) • $($s.Clean.Count) mục • lần chạy tới: $next"
    } else { '⏰ Chưa đặt lịch dọn rác tự động.' }
}

$ui.ScheduleBtn.Add_Click({ Invoke-UI {
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $scheduleXaml))
    $dlg.Owner = $window
    $c = @{}; foreach ($n in 'SchStatus', 'SchFreq', 'SchDay', 'SchTime', 'SchItems', 'SchSave', 'SchRunNow', 'SchDelete', 'SchClose') { $c[$n] = $dlg.FindName($n) }
    foreach ($v in $script:FreqNames.Values) { [void]$c.SchFreq.Items.Add($v) }
    foreach ($v in $script:DayNames) { [void]$c.SchDay.Items.Add($v) }
    $c.SchFreq.SelectedIndex = 1; $c.SchDay.SelectedIndex = 0
    $cur = $null; try { $cur = Get-TWCleanSchedule } catch {}
    if ($cur) {
        $keys = @($script:FreqNames.Keys); $ix = [array]::IndexOf($keys, [string]$cur.Frequency); if ($ix -ge 0) { $c.SchFreq.SelectedIndex = $ix }
        if ($cur.Day) { $c.SchDay.SelectedIndex = [int][DayOfWeek]$cur.Day }
        if ($cur.At) { $c.SchTime.Text = $cur.At }
        $c.SchStatus.Text = "Đang có lịch: $(Format-ScheduleText $cur) – $($cur.Clean.Count) mục. Lưu lại sẽ thay bằng lựa chọn bên dưới."
    } else { $c.SchStatus.Text = 'Chưa có lịch. Chọn thời gian rồi bấm Lưu lịch.'; $c.SchRunNow.IsEnabled = $false; $c.SchDelete.IsEnabled = $false }
    $c.SchFreq.Add_SelectionChanged({ $c.SchDay.IsEnabled = ($c.SchFreq.SelectedIndex -ne 0) })
    $c.SchDay.IsEnabled = ($c.SchFreq.SelectedIndex -ne 0)
    $checked = Get-Checked $script:CleanerRows
    $c.SchItems.Text = "Sẽ dọn $($checked.Count) mục đang tick: " + (($checked | ForEach-Object { $_.Name }) -join '; ')
    if (-not $checked) { $c.SchItems.Text = 'Chưa tick mục nào ở tab Dọn rác.'; $c.SchSave.IsEnabled = $false }

    $c.SchClose.Add_Click({ $dlg.Close() })
    $c.SchSave.Add_Click({
        try {
            $at = [datetime]::ParseExact($c.SchTime.Text.Trim(), 'H:mm', [Globalization.CultureInfo]::InvariantCulture)
        } catch { [void](Show-Msg 'Giờ không hợp lệ. Nhập dạng 12:00 hoặc 7:30.' 'OK' 'Warning' $dlg); return }
        $ids = @($checked | ForEach-Object { $_.Tag.id })
        if ($ids -contains 'win.recyclebin' -and (Show-Msg 'Lịch có cả mục "Thùng rác": file trong Thùng rác sẽ bị xóa vĩnh viễn định kỳ. Vẫn lưu?' 'YesNo' 'Warning' $dlg) -ne 'Yes') { return }
        try {
            $freq = @($script:FreqNames.Keys)[$c.SchFreq.SelectedIndex]
            Register-TWCleanSchedule -CleanIds $ids -Frequency $freq -Day ([DayOfWeek]$c.SchDay.SelectedIndex) -At $at
            Update-ScheduleInfo
            [void](Show-Msg ("Đã lưu lịch. " + $ui.ScheduleInfo.Text.TrimStart('⏰ ')) 'OK' 'Information' $dlg)
            $dlg.Close()
        } catch { Write-TWLog "Không tạo được lịch: $($_.Exception.Message)" 'ERROR'; [void](Show-Msg ("Không tạo được lịch:`n" + $_.Exception.Message) 'OK' 'Error' $dlg) }
    })
    $c.SchRunNow.Add_Click({ try { Start-TWCleanScheduleNow; [void](Show-Msg 'Đã chạy lịch dọn rác. Kết quả ghi trong tab Nhật ký / thư mục nhật ký.' 'OK' 'Information' $dlg) } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Error' $dlg) } })
    $c.SchDelete.Add_Click({
        if ((Show-Msg 'Xóa lịch dọn rác tự động?' 'YesNo' 'Question' $dlg) -ne 'Yes') { return }
        try { Unregister-TWCleanSchedule; Update-ScheduleInfo; $dlg.Close() } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Error' $dlg) }
    })
    [void]$dlg.ShowDialog()
} })

# ================= Xuat / nhap cau hinh =================
$ui.ExportBtn.Add_Click({ Invoke-UI {
    $sfd = New-Object Microsoft.Win32.SaveFileDialog
    $sfd.Filter = 'Cấu hình LAWindows (*.json)|*.json'; $sfd.FileName = 'lawindows-cauhinh.json'
    if (-not $sfd.ShowDialog($window)) { return }
    $clean = @(Get-Checked $script:CleanerRows | ForEach-Object { $_.Tag.id })
    $tweaks = @(Get-Checked $script:TweakRows | ForEach-Object { $_.Tag.id })
    $apps = Get-Checked $script:AppRows
    $store = @($apps | Where-Object { $_.Tag.Kind -eq 'Store' } | ForEach-Object { $_.Tag.PackageName })
    $win32 = @($apps | Where-Object { $_.Tag.Kind -eq 'Win32' } | ForEach-Object { $_.Tag.Name })
    $inst = @(Get-Checked $script:InstRows | ForEach-Object { $_.Tag.id })
    $p = New-TWProfile -Name ([IO.Path]::GetFileNameWithoutExtension($sfd.FileName)) -Clean $clean -Tweaks $tweaks -UninstallStore $store -UninstallWin32 $win32 -Install $inst
    Save-TWProfile $p $sfd.FileName
    [void](Show-Msg ("Đã lưu cấu hình gồm:`n  • $($clean.Count) mục dọn rác`n  • $($tweaks.Count) tinh chỉnh`n  • $($store.Count + $win32.Count) ứng dụng cần gỡ`n  • $($inst.Count) phần mềm cần cài" +
        "`n`nÁp dụng trên máy khác:`n  – Mở LAWindows → Nhập cấu hình (chỉ tick sẵn, bạn tự bấm chạy), hoặc`n  – Chạy dòng lệnh (quyền admin):`n    LAWindows-Cli.ps1 -Config `"$([IO.Path]::GetFileName($sfd.FileName))`" -All -Yes"))
} })

$ui.ImportBtn.Add_Click({ Invoke-UI {
    $ofd = New-Object Microsoft.Win32.OpenFileDialog
    $ofd.Filter = 'Cấu hình LAWindows (*.json)|*.json|Tất cả (*.*)|*.*'
    if (-not $ofd.ShowDialog($window)) { return }
    $p = Read-TWProfile $ofd.FileName
    Use-TabData 'TabApps'; Use-TabData 'TabTweaks'
    $needStore = $p.uninstallStore.Count -gt 0 -and -not $ui.ShowStore.IsChecked
    if ($needStore) { $ui.ShowStore.IsChecked = $true; Update-AppList }
    foreach ($r in $script:CleanerRows) { $r.Selected = ($p.clean -contains $r.Tag.id) }
    foreach ($r in $script:TweakRows) { $r.Selected = ($p.tweaks -contains $r.Tag.id) }
    foreach ($r in $script:InstRows) { $r.Selected = ($p.install -contains $r.Tag.id) }
    $matched = 0
    foreach ($r in $script:AppRows) {
        $hit = $false
        if ($r.Tag.Kind -eq 'Store') { foreach ($n in $p.uninstallStore) { if ($r.Tag.PackageName -like $n) { $hit = $true } } }
        else { foreach ($n in $p.uninstallWin32) { if ($r.Tag.Name -like $n) { $hit = $true } } }
        $r.Selected = $hit; if ($hit) { $matched++ }
    }
    $warn = Test-TWProfile $p
    $ui.AppSearch.Text = ''; $ui.InstSearch.Text = ''
    $msg = "Đã nhập cấu hình '$($p.name)' và tick sẵn:`n  • $(@(Get-Checked $script:CleanerRows).Count) mục dọn rác`n  • $(@(Get-Checked $script:TweakRows).Count) tinh chỉnh`n  • $matched ứng dụng cần gỡ (trên $($p.uninstallStore.Count + $p.uninstallWin32.Count) trong file; số còn lại không có trên máy này)`n  • $(@(Get-Checked $script:InstRows).Count) phần mềm cần cài" +
        "`n`nLAWindows KHÔNG tự chạy gì. Hãy xem lại từng tab rồi bấm nút thực hiện ở tab đó."
    if ($warn.Count) { $msg += "`n`nLưu ý:`n" + (Format-List $warn 6) }
    Write-TWLog "Đã nhập cấu hình: $($ofd.FileName)"
    [void](Show-Msg $msg)
} })

# ================= Cap nhat phan mem (winget upgrade) =================
$script:UpdRows = New-Collection
$ui.UpdGrid.ItemsSource = $script:UpdRows
function Invoke-UpdScan {
    if (-not (Get-TWWingetPath)) { $ui.UpdInfo.Text = 'Máy chưa có winget – hãy cài "App Installer" từ Microsoft Store.'; return }
    Start-Busy 'Đang kiểm tra bản cập nhật…'
    $list = Get-TWWingetUpgrades
    $script:UpdRows.Clear()
    foreach ($u in $list) {
        $r = New-Row; $r.Name = $u.Name; $r.Path = $u.Id; $r.Version = $u.Version; $r.Extra = $u.Available; $r.Tag = $u; $r.Status = 'Có bản mới'
        $script:UpdRows.Add($r)
    }
    $ui.UpdInfo.Text = if ($list.Count) { "$($list.Count) phần mềm có bản mới" } else { 'Mọi phần mềm đều đã là bản mới nhất.' }
    Stop-Busy $ui.UpdInfo.Text
}
$ui.UpdRefreshBtn.Add_Click({ Invoke-UI { Invoke-UpdScan } })
$ui.UpdAllBtn.Add_Click({ foreach ($r in $script:UpdRows) { $r.Selected = ($r.Status -eq 'Có bản mới') } })
$ui.UpdNoneBtn.Add_Click({ foreach ($r in $script:UpdRows) { $r.Selected = $false } })
$ui.UpdRunBtn.Add_Click({ Invoke-UI {
    $rows = Get-Checked $script:UpdRows
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn phần mềm cần cập nhật.'); return }
    $msg = "Cập nhật $($rows.Count) phần mềm bằng winget (chế độ im lặng):`n" + (Format-List @($rows | ForEach-Object { "$($_.Name)  $($_.Version) → $($_.Extra)" }) 15) +
        "`n`nỨng dụng đang mở có thể bị đóng để cập nhật – hãy lưu công việc trước. LAWindows sẽ đồng ý điều khoản cấp phép của từng gói thay bạn. Tiếp tục?"
    if (-not (Confirm-Action $msg)) { return }
    Start-Busy 'Đang cập nhật…'
    $ok = 0; $i = 0
    foreach ($r in $rows) {
        $i++; if ($script:TWCancel) { break }
        Set-TWProgress "Đang cập nhật ($i/$($rows.Count)): $($r.Name)" ($i / $rows.Count * 100)
        $r.Status = 'Đang cập nhật…'
        $res = Install-TWWingetPackage -Id $r.Tag.Id -Verb upgrade
        $r.Status = $res.Message
        if ($res.Success) { $ok++; $r.Selected = $false; $r.Version = $r.Extra }
    }
    Stop-Busy "Đã cập nhật $ok/$($rows.Count) phần mềm"
    [void](Show-Msg "Đã cập nhật $ok/$($rows.Count) phần mềm. Xem cột Trạng thái và tab Nhật ký để biết chi tiết.")
} })

# ================= Loi tat & muc hong =================
$script:BrkRows = New-Collection
$ui.BrkGrid.ItemsSource = $script:BrkRows
function Invoke-BrokenScan {
    Start-Busy 'Đang tìm lối tắt và mục hỏng…'
    Use-TabData 'TabApps'
    Start-Busy 'Đang tìm lối tắt và mục hỏng…'
    $items = Find-TWBrokenItems -InstalledApps $script:AllApps
    $script:BrkRows.Clear()
    foreach ($it in $items) {
        $r = New-Row; $r.Group = $it.Type; $r.Name = $it.Name; $r.Extra = $it.Where; $r.Description = $it.Detail; $r.Path = $it.Path; $r.Tag = $it
        $r.Selected = ($it.Type -ne 'Mục gỡ cài đặt')
        $script:BrkRows.Add($r)
    }
    $ui.BrkSummary.Text = if ($items.Count) { "Tìm thấy $($items.Count) mục hỏng" } else { 'Không có lối tắt hay mục hỏng nào.' }
    Stop-Busy $ui.BrkSummary.Text
}
$ui.BrkScanBtn.Add_Click({ Invoke-UI { Invoke-BrokenScan } })
$ui.BrkAllBtn.Add_Click({ foreach ($r in $script:BrkRows) { $r.Selected = ($r.Status -ne 'Đã xóa') } })
$ui.BrkNoneBtn.Add_Click({ foreach ($r in $script:BrkRows) { $r.Selected = $false } })
$ui.BrkOpenBtn.Add_Click({
    $r = $ui.BrkGrid.SelectedItem; if (-not $r) { $r = Get-Checked $script:BrkRows | Select-Object -First 1 }
    if ($r -and $r.Group -in 'Lối tắt', 'Thư mục rỗng' -and (Test-Path -LiteralPath $r.Path)) { Start-Process explorer.exe "/select,`"$($r.Path)`"" }
})
$ui.BrkDeleteBtn.Add_Click({ Invoke-UI {
    $rows = @(Get-Checked $script:BrkRows | Where-Object { $_.Status -ne 'Đã xóa' })
    if (-not $rows) { [void](Show-Msg 'Chưa chọn mục nào.'); return }
    if (-not (Confirm-Action ("Xóa $($rows.Count) mục hỏng?`n" + (Format-List @($rows | ForEach-Object { "$($_.Group): $($_.Name)" })) + "`n`nLối tắt/thư mục vào Thùng rác, registry được sao lưu trước."))) { return }
    Start-Busy 'Đang xóa…'
    $ok = 0
    foreach ($r in $rows) {
        Set-TWProgress "Đang xóa: $($r.Name)"
        if (Remove-TWBrokenItem $r.Tag) { $r.Status = 'Đã xóa'; $r.Selected = $false; $ok++; if ($r.Group -eq 'Mục gỡ cài đặt') { $script:TabLoaded['TabApps'] = $false } }
        else { $r.Status = 'Lỗi' }
    }
    Stop-Busy "Đã xóa $ok/$($rows.Count) mục"
} })

# ================= Driver cu =================
$script:DrvRows = New-Collection
$script:DrvAll = @()
$ui.DrvGrid.ItemsSource = $script:DrvRows
function Show-DriverRows {
    $script:DrvRows.Clear()
    foreach ($d in $script:DrvAll) {
        if (-not $ui.DrvShowAll.IsChecked -and -not $d.Old) { continue }
        $r = New-Row; $r.Group = $d.Class; $r.Publisher = $d.Provider; $r.Name = $d.Inf; $r.Version = $d.Version
        $r.Extra = if ($d.Date) { ([datetime]$d.Date).ToString('dd/MM/yyyy') } else { '' }
        $r.Path = $d.Driver; $r.Status = $d.State; $r.Tag = $d; $r.Selected = $d.Old
        if ($d.PSObject.Properties['Size']) { $r.Size = $d.Size; $r.HasSize = $true }
        $script:DrvRows.Add($r)
    }
    $old = @($script:DrvAll | Where-Object { $_.Old }); $sum = [long]0; foreach ($d in $old) { $sum += $d.Size }
    $ui.DrvSummary.Text = if ($old.Count) { "$($old.Count) driver cũ, khoảng $(Format-TWSize $sum)" } else { 'Không có driver cũ cần dọn.' }
}
$ui.DrvShowAll.Add_Click({ Show-DriverRows })
$ui.DrvScanBtn.Add_Click({ Invoke-UI {
    if (-not (Test-TWAdmin)) { [void](Show-Msg 'Cần chạy LAWindows với quyền Administrator để đọc kho driver.' 'OK' 'Warning'); return }
    Start-Busy 'Đang đọc kho driver…'
    $list = @(Get-TWDriverPackages)
    foreach ($d in $list) {
        $size = [long]0
        if ($d.Folder -and [IO.Directory]::Exists($d.Folder)) { $size = [LAWindows.SizeJob]::Measure($d.Folder)[0] }
        $d | Add-Member -NotePropertyName Size -NotePropertyValue $size -Force
        Invoke-TWPump
    }
    $script:DrvAll = $list
    Show-DriverRows
    Stop-Busy $ui.DrvSummary.Text
} })
$ui.DrvOldBtn.Add_Click({ foreach ($r in $script:DrvRows) { $r.Selected = [bool]$r.Tag.Old -and $r.Status -ne 'Đã xóa' } })
$ui.DrvNoneBtn.Add_Click({ foreach ($r in $script:DrvRows) { $r.Selected = $false } })
$ui.DrvDeleteBtn.Add_Click({ Invoke-UI {
    $rows = @(Get-Checked $script:DrvRows | Where-Object { $_.Tag.Old -and $_.Status -ne 'Đã xóa' })
    if (-not $rows) { [void](Show-Msg 'Chưa chọn driver cũ nào (chỉ xóa được bản cũ không dùng).'); return }
    $sum = [long]0; foreach ($r in $rows) { $sum += $r.Size }
    if (-not (Confirm-Action ("Xóa $($rows.Count) driver cũ ($(Format-TWSize $sum)) khỏi kho driver?`n" + (Format-List @($rows | ForEach-Object { "$($_.Publisher) $($_.Name) $($_.Version)" })) + "`n`nLAWindows tạo điểm khôi phục trước khi xóa. Tiếp tục?"))) { return }
    Start-Busy 'Đang tạo điểm khôi phục…'
    if (-not (New-TWRestorePoint 'LAWindows - trước khi xóa driver cũ')) {
        if ((Show-Msg 'Không tạo được điểm khôi phục (System Protection có thể đang tắt). Vẫn xóa driver cũ?' 'YesNo' 'Warning') -ne 'Yes') { return }
    }
    $ok = 0; $freed = [long]0; $i = 0
    foreach ($r in $rows) {
        $i++; if ($script:TWCancel) { break }
        Set-TWProgress "Đang xóa driver ($i/$($rows.Count)): $($r.Name) $($r.Version)" ($i / $rows.Count * 100)
        $res = Remove-TWDriverPackage $r.Tag
        $r.Status = $res.Message
        if ($res.Success) { $ok++; $freed += $r.Size; $r.Selected = $false; $r.Status = 'Đã xóa' }
    }
    Stop-Busy "Đã xóa $ok/$($rows.Count) driver cũ, giải phóng khoảng $(Format-TWSize $freed)"
} })

# ================= Thong tin may =================
$script:SysRows = New-Collection
$script:SysItems = @()
$ui.SysGrid.ItemsSource = $script:SysRows
function Update-SysInfo {
    Start-Busy 'Đang đọc thông tin máy…'
    $startup = -1
    try { $startup = @(Get-TWStartupItems | ForEach-Object { $_ } | Where-Object { $_.Enabled -and -not $_.Broken }).Count } catch {}
    $script:SysItems = @(Get-TWSystemReport -StartupCount $startup)
    $script:SysRows.Clear()
    foreach ($it in $script:SysItems) {
        $r = New-Row; $r.Group = $it.Group; $r.Name = $it.Name; $r.Description = $it.Value; $r.Status = $it.Level; $r.Tag = $it
        $script:SysRows.Add($r)
    }
    $adv = @($script:SysItems | Where-Object { $_.Advice } | Sort-Object { if ($_.Level -eq 'Cần xử lý') { 0 } else { 1 } } | ForEach-Object { '• ' + $_.Advice } | Select-Object -Unique)
    $ui.SysAdvice.Text = if ($adv) { $adv -join "`n" } else { 'Máy đang ở trạng thái tốt. Hãy dọn rác định kỳ (có thể đặt lịch ở tab Dọn rác).' }
    $bad = @($script:SysItems | Where-Object { $_.Level -eq 'Cần xử lý' }).Count; $warn = @($script:SysItems | Where-Object { $_.Level -eq 'Nên xem' }).Count
    $ui.SysSummary.Text = "$bad mục cần xử lý, $warn mục nên xem"
    Stop-Busy
}
$ui.SysRefreshBtn.Add_Click({ Invoke-UI { Update-SysInfo } })
$ui.SysSaveBtn.Add_Click({ Invoke-UI {
    if (-not $script:SysItems) { Update-SysInfo }
    $sfd = New-Object Microsoft.Win32.SaveFileDialog
    $sfd.Filter = 'Văn bản (*.txt)|*.txt'; $sfd.FileName = ('LAWindows-thongtin-{0}-{1:yyyyMMdd}.txt' -f $env:COMPUTERNAME, (Get-Date))
    if (-not $sfd.ShowDialog($window)) { return }
    Export-TWSystemReport $script:SysItems $sfd.FileName
    Write-TWLog "Đã lưu báo cáo: $($sfd.FileName)" 'OK'
} })

# ================= Tong quan =================
$script:HomeRows = New-Collection
$ui.HomeGrid.ItemsSource = $script:HomeRows
function Update-Home {
    Start-Busy 'Đang kiểm tra máy…'
    $rows = @($script:CleanerRows | Where-Object { $_.Tag.default -and -not ($_.Tag.admin -and -not (Test-TWAdmin)) })
    $junk = Invoke-CleanerScanRows $rows
    $startup = -1
    try { $startup = @(Get-TWStartupItems | ForEach-Object { $_ } | Where-Object { $_.Enabled -and -not $_.Broken }).Count } catch {}
    Set-TWProgress 'Đang đọc thông tin máy…'
    $facts = Get-TWHealthFacts -JunkBytes $junk -StartupCount $startup
    $h = Get-TWHealthScore $facts
    $script:HomeRows.Clear()
    foreach ($it in $h.Items) {
        $r = New-Row; $r.Name = $it.Title; $r.Description = $it.Value; $r.Status = $it.Level; $r.Extra = $it.Advice; $r.Path = $it.Tab
        $script:HomeRows.Add($r)
    }
    $ui.HomeScore.Text = [string]$h.Score
    $color = switch ($h.Level) { 'Tốt' { '#16A34A' } 'Khá' { '#D97706' } default { '#DC2626' } }
    $ui.HomeRing.Stroke = $color
    $ui.HomeLevel.Text = "Máy đang ở mức: $($h.Level)"
    $todo = @($h.Items | Where-Object { $_.Level -in 'Cần xử lý', 'Nên xem' }).Count
    $ui.HomeSummary.Text = if ($todo) { "$todo việc nên làm (xem bảng bên dưới). Có thể dọn khoảng $(Format-TWSize $junk) file rác." } else { 'Mọi thứ đều ổn. Hãy dọn rác định kỳ để máy luôn gọn.' }
    Stop-Busy
}
$ui.HomeRefreshBtn.Add_Click({ Invoke-UI { Update-Home } })
$ui.HomeGrid.AddHandler([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent, [System.Windows.RoutedEventHandler] {
    param($s, $e)
    $tab = [string]$e.OriginalSource.Tag
    if ($tab -and $ui[$tab]) { $ui.Tabs.SelectedItem = $ui[$tab] }
})
$ui.HomeOptimizeBtn.Add_Click({ Invoke-UI {
    $rows = @($script:CleanerRows | Where-Object { $_.Tag.default -and -not ($_.Tag.admin -and -not (Test-TWAdmin)) })
    $notScanned = @($rows | Where-Object { -not $_.Tag2 })
    if ($notScanned) { Start-Busy 'Đang quét rác…'; [void](Invoke-CleanerScanRows $notScanned); Stop-Busy }
    $sum = [long]0; foreach ($r in $rows) { $sum += $r.Size }
    $msg = "Tối ưu 1 chạm sẽ:`n  • Dọn khoảng $(Format-TWSize $sum) file rác ($($rows.Count) mục được chọn sẵn ở tab Dọn rác; file tạm và bộ đệm bị xóa hẳn, không vào Thùng rác)`n  • Xóa bộ nhớ đệm DNS`n  • Thu gọn RAM của chương trình chạy nền`n`nTiếp tục?"
    if (-not (Confirm-Action $msg)) { return }
    Start-Busy 'Đang tối ưu…'
    $freed = [long]0; $i = 0
    foreach ($r in $rows) {
        $i++; if ($script:TWCancel) { break }
        Set-TWProgress "Đang dọn: $($r.Name)" ($i / [Math]::Max(1, $rows.Count) * 90)
        $res = Invoke-TWCleanerClean $r.Tag $r.Tag2
        $freed += $res.Freed
        $r.Status = if ($res.Skipped) { $res.Note } else { "Đã dọn $(Format-TWSize $res.Freed)" }
        $r.Tag2 = $null; $r.Size = [Math]::Max(0, $r.Size - $res.Freed)
    }
    Set-TWProgress 'Đang xóa bộ nhớ đệm DNS…'
    try { & ipconfig.exe /flushdns | Out-Null } catch {}
    Set-TWProgress 'Đang thu gọn RAM…'
    $trim = Invoke-TWTrimMemory
    Write-TWLog "Tối ưu 1 chạm: dọn $(Format-TWSize $freed), RAM trống thêm $(Format-TWSize $trim.Freed)" 'OK'
    Stop-Busy
    [void](Show-Msg "Đã tối ưu xong:`n  • Giải phóng $(Format-TWSize $freed) ổ đĩa`n  • RAM trống thêm $(Format-TWSize $trim.Freed)`n  • Đã xóa bộ nhớ đệm DNS")
    Update-Home
} })

# ================= Tien trinh =================
$script:ProcRows = New-Collection
$ui.ProcGrid.ItemsSource = $script:ProcRows
function Update-ProcList([switch]$Quiet) {
    if ($script:ProcRefreshing) { return }
    $script:ProcRefreshing = $true
    try {
        if (-not $Quiet) { Start-Busy 'Đang đo mức dùng RAM và CPU…' }
        $snap = @(Invoke-TWBackground -Script { [LAWindows.Procs]::Snapshot(800) })
        $groups = ConvertTo-TWProcessGroups $snap
        $checked = @{}; foreach ($r in $script:ProcRows) { if ($r.Selected) { $checked[$r.Kind] = $true } }
        $sel = if ($ui.ProcGrid.SelectedItem) { $ui.ProcGrid.SelectedItem.Kind } else { $null }
        $script:ProcRows.Clear()
        foreach ($g in $groups) {
            $r = New-Row; $r.Name = $g.Description; $r.Kind = $g.Name; $r.Count = $g.Count; $r.Size = $g.Memory; $r.HasSize = $true
            $r.Version = ('{0:N1} %' -f $g.Cpu); $r.Path = $g.Path; $r.Tag = $g
            $r.Status = if ($g.Protected) { 'Hệ thống' } elseif ($g.Hung) { 'Không phản hồi' } else { '' }
            $r.Selected = [bool]$checked[$g.Name]
            $script:ProcRows.Add($r)
            if ($sel -and $g.Name -eq $sel) { $ui.ProcGrid.SelectedItem = $r }
        }
        $m = Get-TWMemoryStatus
        $ui.ProcRamBar.Value = $m.Load
        $ui.ProcRamBar.Foreground = if ($m.Load -ge 90) { '#DC2626' } elseif ($m.Load -ge 80) { '#D97706' } else { '#2563EB' }
        $ui.ProcRamText.Text = "RAM: đang dùng $(Format-TWSize $m.Used) / $(Format-TWSize $m.Total) ($($m.Load) %) – còn trống $(Format-TWSize $m.Available) · $($snap.Count) tiến trình"
    } finally {
        $script:ProcRefreshing = $false
        if (-not $Quiet) { Stop-Busy }
    }
}
$ui.ProcRefreshBtn.Add_Click({ Invoke-UI { Update-ProcList } })
$ui.ProcEndBtn.Add_Click({ Invoke-UI {
    $t = @(Get-Targets $ui.ProcGrid $script:ProcRows)
    if (-not $t) { [void](Show-Msg 'Hãy tick chọn chương trình cần đóng.'); return }
    $prot = @($t | Where-Object { $_.Tag.Protected }); $t = @($t | Where-Object { -not $_.Tag.Protected })
    if (-not $t) { [void](Show-Msg 'Các mục đã chọn đều là chương trình hệ thống, không thể đóng.'); return }
    $msg = "Đóng các chương trình sau? Dữ liệu chưa lưu trong chúng sẽ mất.`n" + (Format-List @($t | ForEach-Object { "$($_.Name) ($($_.Kind), $($_.SizeText))" }))
    if ($prot) { $msg += "`n`nBỏ qua $($prot.Count) chương trình hệ thống." }
    if (-not (Confirm-Action $msg)) { return }
    Start-Busy 'Đang đóng chương trình…'
    foreach ($r in $t) { try { [void](Stop-TWProcessGroup $r.Tag) } catch { Write-TWLog $_.Exception.Message 'WARN' } }
    Stop-Busy
    Update-ProcList
} })
$ui.ProcTrimBtn.Add_Click({ Invoke-UI {
    Start-Busy 'Đang thu gọn RAM…'
    $res = Invoke-TWTrimMemory
    Stop-Busy
    [void](Show-Msg "Đã thu gọn $($res.Trimmed) chương trình chạy nền.`nRAM trống: $(Format-TWSize $res.Before.Available) → $(Format-TWSize $res.After.Available) (thêm $(Format-TWSize $res.Freed)).`n`nHiệu quả chỉ tạm thời: chương trình sẽ dùng lại RAM khi cần.")
    Update-ProcList
} })
$ui.ProcOpenBtn.Add_Click({
    $r = $ui.ProcGrid.SelectedItem
    if ($r -and $r.Path -and (Test-Path -LiteralPath $r.Path)) { Start-Process explorer.exe "/select,`"$($r.Path)`"" }
})
$script:ProcTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:ProcTimer.Interval = [TimeSpan]::FromSeconds(5)
$script:ProcTimer.Add_Tick({
    if ($ui.ProcAuto.IsChecked -and -not $script:Busy -and $ui.Tabs.SelectedItem -eq $ui.TabProc -and $window.IsActive) {
        try { Update-ProcList -Quiet } catch {}
    }
})
$script:ProcTimer.Start()

# ================= Dich vu & nguon =================
$script:SvcRows = New-Collection
$ui.SvcGrid.ItemsSource = $script:SvcRows
function Update-PowerInfo {
    $plans = Get-TWPowerPlans
    $ui.PwrCombo.ItemsSource = $plans
    $act = $plans | Where-Object Active | Select-Object -First 1
    if ($act) { $ui.PwrCombo.SelectedItem = $act }
    $bat = Test-TWHasBattery
    $ui.PwrInfo.Text = "Đang dùng: $(if ($act) { $act.Name } else { '?' }). " + $(if ($bat) { 'Máy có pin: chế độ hiệu năng cao làm hao pin và nóng hơn, chỉ nên dùng khi cắm sạc.' } else { 'Máy bàn: nên chọn High performance / Hiệu suất tối đa để CPU luôn sẵn sàng.' })
    $p = Get-TWUpdatePause
    $ui.WuInfo.Text = if ($p) { "Đang tạm dừng đến $($p.ToString('dd/MM/yyyy HH:mm')). Nhớ cho chạy lại để nhận bản vá bảo mật." } else { 'Windows Update đang chạy bình thường. Tạm dừng khi cần máy ổn định (thi, làm việc gấp) hoặc mạng yếu; tối đa 5 tuần.' }
}
function Update-SvcList {
    Start-Busy 'Đang đọc dịch vụ…'
    $hdd = $null; try { $ssd = Test-TWPathOnSsd $env:SystemDrive; if ($null -ne $ssd) { $hdd = -not $ssd } } catch {}
    $items = @(Get-TWServiceList -SystemIsHdd $hdd)
    $script:SvcRows.Clear()
    foreach ($it in $items) {
        $r = New-Row; $r.Name = $it.Title + $(if ($it.Recommended) { ' ★' } else { '' }); $r.Group = $it.Group; $r.Status = $it.ModeText
        $r.Kind = if ($it.Running) { 'Có' } else { 'Không' }
        $r.Extra = (@($it.Note, $(if ($it.HasBackup) { 'Đã tắt bởi LAWindows – khôi phục được' })) | Where-Object { $_ }) -join ' · '
        $r.Description = "$($it.Desc) (tên dịch vụ: $($it.Name))"; $r.Tag = $it
        $script:SvcRows.Add($r)
    }
    $off = @($items | Where-Object { $_.Mode -eq 'disabled' }).Count
    $ui.SvcSummary.Text = "$($items.Count) dịch vụ, $off đã tắt"
    Update-PowerInfo
    Stop-Busy
}
$ui.SvcRefreshBtn.Add_Click({ Invoke-UI { Update-SvcList } })
$ui.SvcRecBtn.Add_Click({ foreach ($r in $script:SvcRows) { $r.Selected = ($r.Tag.Recommended -and $r.Tag.Mode -ne 'disabled') } })
$ui.SvcDisableBtn.Add_Click({ Invoke-UI {
    if (-not (Test-TWAdmin)) { [void](Show-Msg 'Cần mở LAWindows bằng quyền Administrator.'); return }
    $t = @(Get-Targets $ui.SvcGrid $script:SvcRows | Where-Object { $_.Tag.Mode -ne 'disabled' })
    if (-not $t) { [void](Show-Msg 'Hãy tick chọn dịch vụ đang bật cần tắt.'); return }
    if (-not (Confirm-Action ("Tắt các dịch vụ sau? Có thể khôi phục bất cứ lúc nào bằng nút Khôi phục.`n" + (Format-List @($t | ForEach-Object { $_.Tag.Title }))))) { return }
    Start-Busy 'Đang tắt dịch vụ…'
    foreach ($r in $t) { try { [void](Disable-TWService $r.Tag) } catch { Write-TWLog "$($r.Tag.Title): $($_.Exception.Message)" 'WARN' } }
    Update-SvcList
} })
$ui.SvcRestoreBtn.Add_Click({ Invoke-UI {
    if (-not (Test-TWAdmin)) { [void](Show-Msg 'Cần mở LAWindows bằng quyền Administrator.'); return }
    $t = @(Get-Targets $ui.SvcGrid $script:SvcRows | Where-Object { $_.Tag.HasBackup })
    if (-not $t) { [void](Show-Msg 'Chọn dịch vụ do LAWindows đã tắt (ghi chú "khôi phục được").'); return }
    Start-Busy 'Đang khôi phục dịch vụ…'
    foreach ($r in $t) { try { [void](Restore-TWService $r.Tag) } catch { Write-TWLog "$($r.Tag.Title): $($_.Exception.Message)" 'WARN' } }
    Update-SvcList
} })
$ui.PwrApplyBtn.Add_Click({ Invoke-UI {
    $p = $ui.PwrCombo.SelectedItem
    if (-not $p) { return }
    Set-TWPowerPlan $p.Guid; Update-PowerInfo
} })
$ui.PwrUltBtn.Add_Click({ Invoke-UI {
    $have = Get-TWPowerPlans | Where-Object { $_.Name -match 'Ultimate|tối đa' } | Select-Object -First 1
    if ($have) { [void](Show-Msg "Máy đã có chế độ $($have.Name). Chọn nó trong danh sách rồi bấm Áp dụng."); return }
    $bat = Test-TWHasBattery
    if (-not (Confirm-Action ("Thêm và bật chế độ nguồn Hiệu suất tối đa (Ultimate Performance)? CPU và ổ đĩa luôn ở mức cao nhất." + $(if ($bat) { "`n`nMáy có pin: sẽ hao pin và nóng hơn nhiều." } else { '' })))) { return }
    $g = Add-TWUltimatePlan; Set-TWPowerPlan $g; Update-PowerInfo
} })
$ui.WuPauseBtn.Add_Click({ Invoke-UI {
    if (-not (Test-TWAdmin)) { [void](Show-Msg 'Cần mở LAWindows bằng quyền Administrator.'); return }
    $w = $ui.WuWeeks.SelectedIndex + 1
    $until = Set-TWUpdatePause $w
    Update-PowerInfo
    [void](Show-Msg "Đã tạm dừng Windows Update đến $($until.ToString('dd/MM/yyyy')). Có thể cho chạy lại bất cứ lúc nào.")
} })
$ui.WuResumeBtn.Add_Click({ Invoke-UI {
    if (-not (Test-TWAdmin)) { [void](Show-Msg 'Cần mở LAWindows bằng quyền Administrator.'); return }
    Resume-TWUpdates; Update-PowerInfo
} })

# ================= Sua loi nhanh =================
foreach ($fx in (Get-TWQuickFixes)) {
    $desc = $fx.Desc + $(if ($fx.Admin) { ' (Cần quyền Administrator.)' } else { '' }) + $(if ($fx.Reboot) { ' Cần khởi động lại máy sau khi sửa.' } else { '' })
    $act = [scriptblock]::Create("Invoke-QuickFixCard '$($fx.Id)'")
    Add-MaintCard $fx.Name $desc @(, @('🔧 Sửa ngay', $act)) $ui.FixPanel
}
function Invoke-QuickFixCard([string]$Id) {
    $fx = Get-TWQuickFixes | Where-Object Id -eq $Id
    if ($fx.Admin -and -not (Test-TWAdmin)) { [void](Show-Msg 'Cần mở LAWindows bằng quyền Administrator để sửa lỗi này.'); return }
    if (-not (Confirm-Action "Sửa lỗi: $($fx.Name)?`n`n$($fx.Desc)")) { return }
    Start-Busy "Đang sửa: $($fx.Name)…"
    $lines = Invoke-TWQuickFix $fx
    Stop-Busy 'Đã sửa xong'
    $tail = @($lines | Select-Object -Last 8) -join "`n"
    [void](Show-Msg ("Đã chạy xong: $($fx.Name)`n`n$tail" + $(if ($fx.Reboot) { "`n`nHãy khởi động lại máy để hoàn tất." } else { '' })))
}

# ================= Tai du lieu khi mo tab lan dau (mo ung dung nhanh tren may yeu) =================
$script:TabLoaded = @{}
# ================= May in & mang LAN =================
$script:PrnRows = New-Collection
$ui.PrnGrid.ItemsSource = $script:PrnRows
$script:PrnData = $null
$script:PrnLoading = $false

function Get-PrnRole { if ($ui.PrnRoleHost.IsChecked) { 'host' } else { 'client' } }
function Update-PrnList {
    if (-not $script:PrnData) {
        $script:PrnData = Get-TWPrintFixData
        $ui.PrnErrCombo.Items.Clear()
        foreach ($e in $script:PrnData.Errors) { [void]$ui.PrnErrCombo.Items.Add("$($e.code) – $($e.title)") }
    }
    $role = Get-PrnRole
    $ui.PrnRoleHint.Text = if ($role -eq 'host') { 'Máy in cắm trực tiếp vào máy này và chia sẻ cho máy khác.' } else { 'Máy này in qua máy in được chia sẻ từ máy khác.' }
    Start-Busy 'Đang kiểm tra máy in và mạng LAN…'
    $keep = @{}; foreach ($r in $script:PrnRows) { if ($r.Selected) { $keep[$r.Tag.id] = $true } }
    $script:PrnRows.Clear()
    $need = 0
    foreach ($f in $script:PrnData.Fixes) {
        if ($f.role -ne 'both' -and $f.role -ne $role) { continue }
        Set-TWProgress "Đang kiểm tra: $($f.name)"
        $st = $null; try { $st = Get-TWPrintFixStatus $f } catch { $st = [pscustomobject]@{ Ok = $false; Text = "Lỗi: $($_.Exception.Message)"; ByUs = $false } }
        $r = New-Row; $r.Tag = $f; $r.Tag2 = $st
        $r.Name = $f.name + $(if ($f.risk) { '  ⚠' } else { '' })
        $r.Group = $script:TWRoleText[[string]$f.role]
        $r.Extra = (@($f.codes) | Where-Object { $_ -like '0x*' }) -join ', '
        $r.Path = $st.Text
        $r.Status = if ($st.Ok -and $st.ByUs) { 'Đã sửa (hoàn tác được)' } elseif ($st.Ok) { 'Đã ổn' } elseif ($f.risk -or $f.optional) { 'Chỉ sửa khi gặp lỗi' } else { 'Cần sửa' }
        $r.Description = $f.desc + $(if ($f.risk) { "`n⚠ " + $f.risk } else { '' }) + $(if ($f.reboot) { ' Cần khởi động lại máy sau khi sửa.' } else { '' })
        if (-not $st.Ok -and -not $f.risk -and -not $f.optional) { $need++ }
        $r.Selected = $keep.ContainsKey($f.id) -or (-not $st.Ok -and -not $f.risk -and -not $f.optional)
        $script:PrnRows.Add($r)
    }
    $ui.PrnSummary.Text = if ($need) { "$need mục cần sửa" } else { 'Các mục cơ bản đã ổn' }
    Stop-Busy $ui.PrnSummary.Text
}
$ui.PrnRoleHost.Add_Checked({ if (-not $script:PrnLoading) { Invoke-UI { Update-PrnList } } })
$ui.PrnRoleClient.Add_Checked({ if (-not $script:PrnLoading) { Invoke-UI { Update-PrnList } } })
$ui.PrnCheckBtn.Add_Click({ Invoke-UI { Update-PrnList } })

$ui.PrnErrBtn.Add_Click({ Invoke-UI {
    if (-not $script:PrnData) { Update-PrnList }
    $txt = [string]$ui.PrnErrCombo.Text
    $code = ($txt -split '[\s–-]+' | Where-Object { $_ } | Select-Object -First 1)
    $e = Find-TWPrintError $code $script:PrnData
    if (-not $e) { $ui.PrnErrInfo.Text = "Chưa có hướng dẫn cho mã '$code'. Thử bấm Kiểm tra lại và sửa các mục 'Cần sửa', hoặc dùng Sửa lỗi nhanh → Máy in kẹt lệnh in."; return }
    $here = @(); $other = @()
    foreach ($r in $script:PrnRows) { $r.Selected = $false }
    foreach ($id in @($e.fixes)) {
        $row = $script:PrnRows | Where-Object { $_.Tag.id -eq $id } | Select-Object -First 1
        $fix = $script:PrnData.Fixes | Where-Object { $_.id -eq $id } | Select-Object -First 1
        if ($row) { if (-not $row.Tag2.Ok) { $row.Selected = $true; $here += $fix.name } }
        elseif ($fix) { $other += "$($fix.name) ($($script:TWRoleText[[string]$fix.role]))" }
    }
    $msg = "$($e.title): $($e.advice)"
    if ($here) { $msg += "`nĐã chọn sẵn trên máy này: " + ($here -join '; ') + '.' } else { $msg += "`nTrên máy này các mục liên quan đều đã ổn." }
    if ($other) { $msg += "`nCần làm thêm trên máy kia: " + ($other -join '; ') + '.' }
    $ui.PrnErrInfo.Text = $msg
} })

$ui.PrnFixBtn.Add_Click({ Invoke-UI {
    $rows = @(Get-Checked $script:PrnRows)
    if (-not $rows) { [void](Show-Msg 'Chưa chọn mục nào.'); return }
    if (($rows | Where-Object { $_.Tag.admin -ne $false }) -and -not (Test-TWAdmin)) { [void](Show-Msg 'Cần mở LAWindows bằng quyền Administrator để sửa các mục này.'); return }
    $risky = @($rows | Where-Object { $_.Tag.risk })
    $msg = "Sửa $($rows.Count) mục:`n" + (Format-List @($rows | ForEach-Object { $_.Tag.name }))
    if ($risky) { $msg += "`n`n⚠ Các mục sau hạ mức bảo mật, chỉ nên dùng trong mạng LAN tin cậy và hoàn tác khi không cần:`n" + (($risky | ForEach-Object { "• $($_.Tag.name): $($_.Tag.risk)" }) -join "`n") }
    if (-not (Confirm-Action ($msg + "`n`nTiếp tục?"))) { return }
    Start-Busy 'Đang sửa…'
    $ok = 0; $reboot = $false
    foreach ($r in $rows) {
        Set-TWProgress "Đang sửa: $($r.Tag.name)"
        try { if (Invoke-TWPrintFix $r.Tag) { $ok++; if ($r.Tag.reboot) { $reboot = $true } } } catch { Write-TWLog "$($r.Tag.name): $($_.Exception.Message)" 'ERROR' }
        $r.Selected = $false
    }
    Stop-Busy "Đã sửa $ok/$($rows.Count) mục"
    Update-PrnList
    [void](Show-Msg ("Đã sửa $ok/$($rows.Count) mục." + $(if ($reboot) { "`nCần khởi động lại máy để thay đổi về SMB có hiệu lực." } else { '' }) + "`nThử kết nối / in lại. Nếu vẫn lỗi, xem chi tiết ở tab Nhật ký."))
} })

$ui.PrnUndoBtn.Add_Click({ Invoke-UI {
    $rows = @(Get-Checked $script:PrnRows)
    if (-not $rows) { [void](Show-Msg 'Chưa chọn mục nào.'); return }
    $mine = @($rows | Where-Object { $_.Tag2.ByUs })
    $skip = @($rows | Where-Object { -not $_.Tag2.ByUs })
    if (-not $mine) { [void](Show-Msg 'Các mục đã chọn không do LAWindows sửa nên không có gì để hoàn tác.'); return }
    $msg = "Hoàn tác $($mine.Count) mục về như trước khi LAWindows sửa:`n" + (Format-List @($mine | ForEach-Object { $_.Tag.name }))
    if ($skip) { $msg += "`n`nBỏ qua (không do LAWindows sửa): " + (($skip | ForEach-Object { $_.Tag.name }) -join '; ') }
    if (-not (Confirm-Action ($msg + "`n`nTiếp tục?"))) { return }
    Start-Busy 'Đang hoàn tác…'
    foreach ($r in $mine) { try { [void](Undo-TWPrintFix $r.Tag) } catch { Write-TWLog "$($r.Tag.name): $($_.Exception.Message)" 'ERROR' }; $r.Selected = $false }
    Stop-Busy 'Đã hoàn tác'
    Update-PrnList
} })

$ui.PrnSpoolerBtn.Add_Click({ Invoke-UI {
    if (-not (Test-TWAdmin)) { [void](Show-Msg 'Cần mở LAWindows bằng quyền Administrator.'); return }
    Start-Busy 'Đang chạy lại Print Spooler…'
    $ok = Restart-TWSpooler
    Stop-Busy $(if ($ok) { 'Đã chạy lại Print Spooler' } else { 'Không chạy lại được Print Spooler – xem Nhật ký' })
} })

$ui.PrnTestBtn.Add_Click({ Invoke-UI {
    $srv = $ui.PrnServer.Text.Trim().TrimStart('\').Split('\')[0]
    if (-not $srv) { [void](Show-Msg 'Nhập tên máy hoặc địa chỉ IP của máy cắm máy in (vd PC-KETOAN hoặc 192.168.1.10).'); return }
    Start-Busy "Đang kiểm tra $srv…"
    $res = @(Invoke-TWBackground -Script { param($s) Test-TWPrintServer $s } -Arguments @($srv) -Functions @('Test-TWPrintServer', 'Test-TWTcpPort') -Status "Đang kiểm tra kết nối tới $srv…") | Select-Object -Last 1
    $ui.PrnShareCombo.Items.Clear()
    if (-not $res) { Stop-Busy 'Đã dừng'; return }
    $lines = @("Địa chỉ: $(if ($res.Address) { $res.Address } else { 'không tìm thấy' }) · Ping: $(if ($res.Ping) { 'được' } else { 'không (có thể do tường lửa chặn ping)' }) · Cổng chia sẻ 445: $(if ($res.Smb) { 'mở' } else { 'đóng' }) · Cổng RPC 135: $(if ($res.Rpc) { 'mở' } else { 'đóng' })")
    foreach ($p in @($res.Printers)) { [void]$ui.PrnShareCombo.Items.Add([pscustomobject]@{ Name = $p.ShareName; Conn = "\\$($res.Server)\$($p.ShareName)" }) }
    if ($ui.PrnShareCombo.Items.Count) { $ui.PrnShareCombo.SelectedIndex = 0; $lines += "Tìm thấy $($ui.PrnShareCombo.Items.Count) máy in chia sẻ. Chọn máy in rồi bấm Thêm máy in." }
    if ($res.Error) { $lines += $res.Error }
    $ui.PrnTestInfo.Text = $lines -join "`n"
    Stop-Busy "Kiểm tra $srv xong"
} })

$ui.PrnAddBtn.Add_Click({ Invoke-UI {
    $sel = $ui.PrnShareCombo.SelectedItem
    if (-not $sel) { [void](Show-Msg 'Bấm Kiểm tra máy chủ rồi chọn máy in cần thêm.'); return }
    Start-Busy "Đang thêm máy in $($sel.Conn)… (có thể mất 1–2 phút để cài driver)"
    $conn = $sel.Conn
    $res = @(Invoke-TWBackground -Script { param($c) Add-TWSharedPrinter $c } -Arguments @($conn) -Functions @('Add-TWSharedPrinter', 'Get-TWPrintErrorCode', 'ConvertTo-TWErrorCode') -Status "Đang thêm máy in $conn…") | Select-Object -Last 1
    Stop-Busy
    if ($res -and $res.Ok) { Write-TWLog "Đã thêm máy in $conn" 'OK' } else { Write-TWLog "Không thêm được máy in $($conn): $(if ($res) { $res.Message } else { 'đã dừng' })" 'ERROR' }
    if ($res -and $res.Ok) { $ui.PrnTestInfo.Text = "Đã thêm máy in $conn. Vào Cài đặt → Máy in để in thử."; [void](Show-Msg "Đã thêm máy in $conn."); return }
    $code = if ($res) { $res.Code } else { $null }
    $e = if ($code) { Find-TWPrintError $code $script:PrnData } else { $null }
    $ui.PrnTestInfo.Text = "Không thêm được máy in: $(if ($res) { $res.Message } else { 'đã dừng' })"
    if ($e) {
        $ui.PrnErrCombo.Text = "$($e.code) – $($e.title)"
        $ui.PrnErrBtn.RaiseEvent((New-Object System.Windows.RoutedEventArgs ([System.Windows.Controls.Button]::ClickEvent)))
        [void](Show-Msg "Windows báo lỗi $($e.code). LAWindows đã chọn sẵn cách sửa ở bảng phía trên – bấm Sửa mục đã chọn rồi thử thêm lại." 'OK' 'Warning')
    }
} })

$script:TabLoaders = @{
    TabPrint   = {
        if (-not $ui.PrnRoleHost.IsChecked -and -not $ui.PrnRoleClient.IsChecked) {
            $script:PrnLoading = $true
            $shared = @(Get-Printer -ErrorAction SilentlyContinue | Where-Object { $_.Shared -and $_.Type -eq 'Local' })
            if ($shared) { $ui.PrnRoleHost.IsChecked = $true } else { $ui.PrnRoleClient.IsChecked = $true }
            $script:PrnLoading = $false
        }
        Update-PrnList
    }
    TabApps    = { Update-AppList }
    TabInstall = { if (-not $script:TabLoaded['TabApps']) { $script:TabLoaded['TabApps'] = $true; Update-AppList } else { Update-InstallRows } }
    TabUpdates = { Invoke-UpdScan }
    TabStartup = { Update-StartupList }
    TabTweaks  = { Update-TweakStatus }
    TabBroken  = { Invoke-BrokenScan }
    TabSys     = { Update-SysInfo }
    TabHome    = { Update-Home }
    TabProc    = { Update-ProcList }
    TabSvc     = { Update-SvcList }
}
function Use-TabData([string]$Name) {
    if ($script:TabLoaded[$Name]) { return }
    $script:TabLoaded[$Name] = $true
    & $script:TabLoaders[$Name]
}
$ui.Tabs.Add_SelectionChanged({
    param($s, $e)
    if ($e.OriginalSource -ne $ui.Tabs) { return }
    $n = [string]$ui.Tabs.SelectedItem.Name
    if (-not $n -or -not $script:TabLoaders.ContainsKey($n) -or $script:TabLoaded[$n]) { return }
    $script:PendingTab = $n
    [void]$window.Dispatcher.BeginInvoke([Action] { $t = $script:PendingTab; if ($t -and -not $script:TabLoaded[$t]) { Invoke-UI { Use-TabData $t } } }, [System.Windows.Threading.DispatcherPriority]::Background)
})

# ================= Tu cap nhat LAWindows tu GitHub =================
$script:UpdInfoLatest = $null
function Show-UpdateBanner($Info) {
    $script:UpdInfoLatest = $Info
    $ui.UpdateBanner.Content = "⬆ Có bản mới v$($Info.Latest)"
    $ui.UpdateBanner.Visibility = 'Visible'
}
function Invoke-SelfUpdate($Info) {
    $notes = if ($Info.Notes) { $Info.Notes.Trim() } else { '' }
    if ($notes.Length -gt 900) { $notes = $notes.Substring(0, 900) + '…' }
    $msg = "Có LAWindows v$($Info.Latest) (bạn đang dùng v$($Info.Current)).`n`n$notes`n`nTải về và cập nhật ngay? LAWindows sẽ tự mở lại."
    $ans = Show-Msg $msg 'YesNoCancel' 'Question'
    if ($ans -eq 'No') { $st = Get-TWSettings; $st.skipVersion = $Info.Latest; Save-TWSettings $st; $ui.UpdateBanner.Visibility = 'Collapsed'; return }
    if ($ans -ne 'Yes') { return }
    Start-Busy 'Đang cập nhật LAWindows…'
    $dst = Install-TWUpdate $Info
    Stop-Busy 'Đã cập nhật – đang mở lại'
    $ps = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    Start-Process $ps -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-WindowStyle', 'Hidden', '-File', "`"$(Join-Path $dst 'LAWindows.ps1')`"", '-NoElevate') -WindowStyle Hidden
    $window.Close()
}
$ui.UpdateBanner.Add_Click({ Invoke-UI { if ($script:UpdInfoLatest) { Invoke-SelfUpdate $script:UpdInfoLatest } } })

function Start-AutoUpdateCheck {
    $st = Get-TWSettings
    if (-not $st.autoCheckUpdate) { return }
    $last = [datetime]::MinValue
    if ($st.lastUpdateCheck) { [void][datetime]::TryParseExact([string]$st.lastUpdateCheck, 'o', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::RoundtripKind, [ref]$last) }
    if (((Get-Date) - $last).TotalHours -lt 20) { return }
    try { $script:AutoUpdJob = Start-TWUpdateCheck } catch { return }
    $script:AutoUpdTimer = New-Object System.Windows.Threading.DispatcherTimer
    $script:AutoUpdTimer.Interval = [TimeSpan]::FromMilliseconds(700)
    $script:AutoUpdTimer.Add_Tick({
        if (-not $script:AutoUpdJob.Done) { return }
        $script:AutoUpdTimer.Stop()
        if ($script:AutoUpdJob.Error) { return }
        try {
            $info = ConvertFrom-TWReleaseJson $script:AutoUpdJob.Text
            $st = Get-TWSettings; $st.lastUpdateCheck = (Get-Date).ToString('o'); Save-TWSettings $st
            if ($info.Newer -and $info.Latest -ne $st.skipVersion) { Show-UpdateBanner $info; Write-TWLog "Có bản mới LAWindows v$($info.Latest)" }
        } catch {}
    })
    $script:AutoUpdTimer.Start()
}

function Invoke-ManualUpdateCheck {
    Start-Busy 'Đang kiểm tra…'
    try { $info = Test-TWUpdate } catch { Stop-Busy; [void](Show-Msg ("Không kiểm tra được: " + $_.Exception.Message + "`n(Nếu kho GitHub chưa có bản phát hành nào thì đây là bình thường.)") 'OK' 'Warning'); return }
    Stop-Busy
    if ($info.Newer) { Show-UpdateBanner $info; Invoke-SelfUpdate $info } else { [void](Show-Msg "Bạn đang dùng bản mới nhất (v$($info.Current)).") }
}
$cfgRepo = (Get-TWUpdateConfig).repo
$ui.AboutUpdateBtn.Add_Click({ Invoke-UI { Invoke-ManualUpdateCheck } })
$ui.AboutGithubBtn.Add_Click({ if ($cfgRepo) { Start-Process "https://github.com/$cfgRepo" } })
$ui.AboutChangesBtn.Add_Click({ if ($cfgRepo) { Start-Process "https://github.com/$cfgRepo/releases" } })
Add-MaintCard 'Cập nhật LAWindows' "Đang dùng v$(Get-TWVersion). Bản mới được phát hành trên GitHub ($cfgRepo); LAWindows tự kiểm tra mỗi ngày một lần khi mở và hỏi trước khi cập nhật." @(
    @('Kiểm tra bản mới', { Invoke-ManualUpdateCheck }),
    @('Bật/tắt tự kiểm tra', { $st = Get-TWSettings; $st.autoCheckUpdate = -not [bool]$st.autoCheckUpdate; Save-TWSettings $st; [void](Show-Msg $(if ($st.autoCheckUpdate) { 'Đã BẬT tự kiểm tra bản mới khi mở LAWindows.' } else { 'Đã TẮT tự kiểm tra bản mới.' })) }),
    @('Trang GitHub', { if ($cfgRepo) { Start-Process "https://github.com/$cfgRepo/releases" } })
)
Add-MaintCard 'Gỡ LAWindows khỏi máy' 'Xóa lịch dọn tự động, lối tắt trong Start Menu và bản cài trong C:\Program Files\LAWindows. Thư mục sao lưu (.reg) trong %LOCALAPPDATA%\LAWindows được giữ lại.' @(
    , @('Gỡ LAWindows', {
        if (-not (Confirm-Action "Gỡ LAWindows khỏi máy?`n  • Xóa lịch dọn rác tự động (nếu có)`n  • Xóa lối tắt LAWindows trong Start Menu`n  • Xóa thư mục C:\Program Files\LAWindows`nLAWindows sẽ đóng lại sau khi gỡ.")) { return }
        try { Unregister-TWCleanSchedule } catch {}
        $lnk = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'LAWindows.lnk'
        if (Test-Path -LiteralPath $lnk) { Remove-Item -LiteralPath $lnk -Force -ErrorAction SilentlyContinue }
        $inst = Get-TWInstallDir
        if (Test-Path -LiteralPath $inst) {
            Start-Process cmd.exe -ArgumentList "/c timeout /t 4 /nobreak >nul & rmdir /s /q `"$inst`"" -WindowStyle Hidden
        }
        Write-TWLog 'Đã gỡ LAWindows' 'OK'
        [void](Show-Msg 'Đã gỡ LAWindows. Cửa sổ sẽ đóng lại.')
        $window.Close()
    })
)

# ================= Nhat ky =================
$ui.LogOpenBtn.Add_Click({ Start-Process explorer.exe "`"$script:TWDataDir`"" })
$ui.LogClearBtn.Add_Click({ $ui.LogBox.Clear() })

# ================= Khoi dong ung dung =================
$window.Add_ContentRendered({
    Invoke-UI {
        Write-TWLog "LAWindows khởi động – $(Get-TWWindowsCaption) – Admin: $(Test-TWAdmin)"
        if ($script:TWMigratedData) { Write-TWLog 'Đã chép dữ liệu cũ của TidyWin (sao lưu, nhật ký, cài đặt) sang LAWindows' 'OK' }
        if (-not $RenderTo) { try { [void](Repair-TWBackgroundAppsPolicy) } catch {} }
        if (-not $RenderTo) { try { Invoke-TWLegacyCleanup } catch { Write-TWLog "Chuyển dữ liệu TidyWin cũ: $($_.Exception.Message)" 'WARN' } }
        Update-ScheduleInfo
        if (-not $RenderTo) { Start-AutoUpdateCheck }
        if (-not $RenderTo) { [void]$window.Dispatcher.BeginInvoke([Action] { Invoke-UI { Use-TabData 'TabHome' } }, [System.Windows.Threading.DispatcherPriority]::Background) }
    }
})

if ($RenderTo) {
    # Che do kiem thu: mo cua so ngoai man hinh, chay cac thao tac CHI DOC, chup tung tab ra PNG roi dong.
    $window.WindowStartupLocation = 'Manual'; $window.Left = -4000; $window.Top = 0; $window.ShowActivated = $false
    $window.Show()
    function Invoke-TestPump([int]$ms) { $sw = [Diagnostics.Stopwatch]::StartNew(); while ($sw.ElapsedMilliseconds -lt $ms) { $script:PumpWatch.Restart(); Start-Sleep -Milliseconds 45; & $script:TWPumpHandler } }
    Invoke-TestPump 1500
    $click = { param($btn) $btn.RaiseEvent((New-Object System.Windows.RoutedEventArgs ([System.Windows.Controls.Button]::ClickEvent))) }
    & $click $ui.CleanScanBtn; Invoke-TestPump 500
    $ui.DiskPath.Text = $env:LOCALAPPDATA; & $click $ui.DiskScanBtn; Invoke-TestPump 500
    $ui.DupModeLarge.IsChecked = $true; $ui.DupPath.Text = (Join-Path $env:USERPROFILE 'Downloads'); & $click $ui.DupScanBtn; Invoke-TestPump 500
    # Hop thoai: mo, bam thu nut (kiem tra bien trong handler), chup anh, dong
    $script:DlgN = 0
    $timer = New-Object System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(1500)
    $timer.Add_Tick({
        foreach ($w in @($window.OwnedWindows)) {
            $b = $w.FindName('LoSelectHigh'); if ($b) { & $click $b }
            $f = $w.FindName('SchFreq'); if ($f) { $f.SelectedIndex = 0 }
            $w.UpdateLayout()
            $ct = $w.Content
            $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap ([int]$ct.ActualWidth), ([int]$ct.ActualHeight), 96, 96, ([System.Windows.Media.PixelFormats]::Pbgra32)
            $rtb.Render($ct)
            $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder; $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtb))
            $script:DlgN++; $fs = [IO.File]::Create(('{0}-dlg{1}.png' -f $RenderTo, $script:DlgN)); $enc.Save($fs); $fs.Close()
            $w.Close()
        }
    })
    $timer.Start()
    Show-LeftoverDialog @(
        [pscustomobject]@{ Type = 'Thư mục'; Path = 'C:\Program Files\FakeApp'; Level = 'Cao'; Reason = 'Thư mục cài đặt (dữ liệu giả để kiểm thử)'; Size = 1048576; Selected = $false; AppName = 'Fake App' },
        [pscustomobject]@{ Type = 'Registry'; Path = 'HKEY_CURRENT_USER\Software\FakeVendor'; Level = 'Thấp'; Reason = 'Trùng tên (giả)'; Size = -1; Selected = $true; AppName = 'Fake App' })
    & $click $ui.ScheduleBtn
    $timer.Stop()
    for ($i = 0; $i -lt $ui.Tabs.Items.Count; $i++) {
        $ui.Tabs.SelectedIndex = $i
        $n = [string]$ui.Tabs.SelectedItem.Name
        if ($n -and $script:TabLoaders.ContainsKey($n)) { Invoke-UI { Use-TabData $n } }
        Invoke-TestPump 400
        $content = $window.Content
        $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap ([int]$content.ActualWidth), ([int]$content.ActualHeight), 96, 96, ([System.Windows.Media.PixelFormats]::Pbgra32)
        $rtb.Render($content)
        $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
        $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtb))
        $fs = [IO.File]::Create(('{0}-{1}.png' -f $RenderTo, $i)); $enc.Save($fs); $fs.Close()
    }
    $window.Close()
    return
}

[void]$window.ShowDialog()
