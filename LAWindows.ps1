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
. "$here\lib\Install.ps1"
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
. "$here\lib\Dashboard.ps1"
. "$here\lib\Network.ps1"
. "$here\lib\PrinterTools.ps1"
. "$here\lib\Backup.ps1"
. "$here\lib\Presets.ps1"
. "$here\lib\Setup.ps1"
. "$here\lib\DirectInstall.ps1"
. "$here\lib\Prereqs.ps1"
. "$here\lib\Stats.ps1"
Initialize-TWEnvironment
$script:TWInteractive = -not $RenderTo

[xml]$themeXaml = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <!-- Bang mau toi: nen #12151B, the #1A1E25, nhan #14B8A6 (xanh ngoc) -->
  <SolidColorBrush x:Key="{x:Static SystemColors.ControlBrushKey}" Color="#1A1E25"/>
  <SolidColorBrush x:Key="{x:Static SystemColors.WindowBrushKey}" Color="#1A1E25"/>
  <SolidColorBrush x:Key="{x:Static SystemColors.ControlTextBrushKey}" Color="#E5E7EB"/>
  <SolidColorBrush x:Key="{x:Static SystemColors.WindowTextBrushKey}" Color="#E5E7EB"/>
  <SolidColorBrush x:Key="{x:Static SystemColors.HighlightBrushKey}" Color="#134E4A"/>
  <SolidColorBrush x:Key="{x:Static SystemColors.HighlightTextBrushKey}" Color="#F0FDFA"/>
  <SolidColorBrush x:Key="{x:Static SystemColors.GrayTextBrushKey}" Color="#6B7280"/>

  <!-- Nut -->
  <Style TargetType="Button">
    <Setter Property="Padding" Value="14,7"/>
    <Setter Property="Margin" Value="0,0,8,0"/>
    <Setter Property="Background" Value="#222731"/>
    <Setter Property="Foreground" Value="#E5E7EB"/>
    <Setter Property="BorderBrush" Value="#363E4B"/>
    <Setter Property="BorderThickness" Value="1"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
            <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center" RecognizesAccessKey="False"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="BorderBrush" Value="#14B8A6"/></Trigger>
            <Trigger Property="IsPressed" Value="True"><Setter TargetName="bd" Property="Opacity" Value="0.75"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="bd" Property="Opacity" Value="0.4"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
    <Setter Property="Background" Value="#0D9488"/><Setter Property="Foreground" Value="White"/><Setter Property="BorderBrush" Value="#0D9488"/><Setter Property="FontWeight" Value="SemiBold"/>
    <Style.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#14B8A6"/></Trigger></Style.Triggers>
  </Style>
  <Style x:Key="Danger" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
    <Setter Property="Background" Value="#3B1A1D"/><Setter Property="Foreground" Value="#FCA5A5"/><Setter Property="BorderBrush" Value="#7F1D1D"/><Setter Property="FontWeight" Value="SemiBold"/>
    <Style.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#B91C1C"/><Setter Property="Foreground" Value="White"/></Trigger></Style.Triggers>
  </Style>
  <Style x:Key="Accent" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
    <Setter Property="Background" Value="#123A38"/><Setter Property="Foreground" Value="#5EEAD4"/><Setter Property="BorderBrush" Value="#14B8A6"/><Setter Property="FontWeight" Value="SemiBold"/>
    <Style.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#17504C"/></Trigger></Style.Triggers>
  </Style>
  <Style x:Key="Tool" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
    <Setter Property="Background" Value="#1D2129"/><Setter Property="BorderBrush" Value="#2A303B"/><Setter Property="Margin" Value="0,0,8,8"/><Setter Property="Padding" Value="12,9"/>
  </Style>
  <!-- Nut gat 2 lua chon (Sang/Toi, VI/EN) o thanh ben -->
  <Style x:Key="SegBtn" TargetType="Button">
    <Setter Property="Foreground" Value="#8B95A3"/><Setter Property="Background" Value="Transparent"/><Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FontSize" Value="11.5"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="MinWidth" Value="40"/><Setter Property="Height" Value="24"/>
    <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
      <Border Background="{TemplateBinding Background}" CornerRadius="11" Padding="10,0"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
    </ControlTemplate></Setter.Value></Setter>
    <Style.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Foreground" Value="#2DD4BF"/></Trigger></Style.Triggers>
  </Style>
  <Style x:Key="IconBtn" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
    <Setter Property="Background" Value="Transparent"/><Setter Property="BorderThickness" Value="0"/><Setter Property="Padding" Value="5,2"/><Setter Property="Margin" Value="6,0,0,0"/>
    <Setter Property="Foreground" Value="#8B95A3"/><Setter Property="FontFamily" Value="Segoe MDL2 Assets"/><Setter Property="FontSize" Value="12"/>
    <Style.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Foreground" Value="#2DD4BF"/></Trigger></Style.Triggers>
  </Style>

  <!-- Chu -->
  <Style x:Key="Hint" TargetType="TextBlock"><Setter Property="Foreground" Value="#8B95A3"/><Setter Property="TextWrapping" Value="Wrap"/></Style>
  <Style x:Key="H2" TargetType="TextBlock"><Setter Property="FontSize" Value="15"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Foreground" Value="#F3F4F6"/><Setter Property="VerticalAlignment" Value="Center"/></Style>
  <Style x:Key="Lbl" TargetType="TextBlock"><Setter Property="Foreground" Value="#8B95A3"/><Setter Property="FontSize" Value="12.5"/><Setter Property="Margin" Value="0,0,0,8"/><Setter Property="VerticalAlignment" Value="Center"/></Style>
  <Style x:Key="Val" TargetType="TextBlock"><Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="Margin" Value="0,0,0,8"/><Setter Property="VerticalAlignment" Value="Center"/><Setter Property="TextTrimming" Value="CharacterEllipsis"/></Style>
  <Style x:Key="Summary" TargetType="TextBlock"><Setter Property="Foreground" Value="#2DD4BF"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="VerticalAlignment" Value="Center"/><Setter Property="Margin" Value="8,0,0,0"/></Style>
  <Style x:Key="CardIcon" TargetType="TextBlock"><Setter Property="FontFamily" Value="Segoe MDL2 Assets"/><Setter Property="FontSize" Value="15"/><Setter Property="Foreground" Value="#2DD4BF"/><Setter Property="Margin" Value="0,1,10,0"/><Setter Property="VerticalAlignment" Value="Center"/></Style>
  <Style x:Key="NavIcon" TargetType="TextBlock"><Setter Property="FontFamily" Value="Segoe MDL2 Assets"/><Setter Property="FontSize" Value="15"/><Setter Property="Width" Value="22"/><Setter Property="Margin" Value="0,1,10,0"/><Setter Property="VerticalAlignment" Value="Center"/></Style>
  <Style x:Key="LevelText" TargetType="TextBlock">
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Style.Triggers>
      <DataTrigger Binding="{Binding Status}" Value="Cần xử lý"><Setter Property="Foreground" Value="#F87171"/></DataTrigger>
      <DataTrigger Binding="{Binding Status}" Value="Nên xem"><Setter Property="Foreground" Value="#FBBF24"/></DataTrigger>
      <DataTrigger Binding="{Binding Status}" Value="Tốt"><Setter Property="Foreground" Value="#4ADE80"/></DataTrigger>
      <DataTrigger Binding="{Binding Status}" Value="Thông tin"><Setter Property="Foreground" Value="#8B95A3"/><Setter Property="FontWeight" Value="Normal"/></DataTrigger>
    </Style.Triggers>
  </Style>
  <Style TargetType="Hyperlink"><Setter Property="Foreground" Value="#2DD4BF"/></Style>

  <!-- The -->
  <Style x:Key="Panel" TargetType="Border">
    <Setter Property="Background" Value="#1A1E25"/><Setter Property="BorderBrush" Value="#262C36"/><Setter Property="BorderThickness" Value="1"/>
    <Setter Property="CornerRadius" Value="10"/><Setter Property="Padding" Value="18,16"/>
  </Style>
  <Style x:Key="Card" TargetType="Border" BasedOn="{StaticResource Panel}">
    <Setter Property="Margin" Value="0,0,12,12"/><Setter Property="Width" Value="345"/>
  </Style>
  <Style x:Key="Stat" TargetType="Border">
    <Setter Property="Background" Value="#20252D"/><Setter Property="CornerRadius" Value="8"/><Setter Property="Padding" Value="10,10"/><Setter Property="Margin" Value="0,0,10,0"/>
  </Style>

  <!-- O chon -->
  <Style TargetType="CheckBox">
    <Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="VerticalAlignment" Value="Center"/><Setter Property="Margin" Value="0,0,14,0"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="CheckBox">
          <StackPanel Orientation="Horizontal" Background="Transparent">
            <Border x:Name="box" Width="17" Height="17" CornerRadius="4" BorderThickness="1.5" BorderBrush="#4B5563" Background="#161A20" VerticalAlignment="Center">
              <Path x:Name="mark" Data="M2.5,7 L5.5,10 L11.5,3.5" Stroke="White" StrokeThickness="2" Visibility="Collapsed"/>
            </Border>
            <ContentPresenter x:Name="cp" Margin="8,0,0,0" VerticalAlignment="Center" RecognizesAccessKey="False"/>
          </StackPanel>
          <ControlTemplate.Triggers>
            <Trigger Property="HasContent" Value="False"><Setter TargetName="cp" Property="Visibility" Value="Collapsed"/></Trigger>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="box" Property="BorderBrush" Value="#14B8A6"/></Trigger>
            <Trigger Property="IsChecked" Value="True"><Setter TargetName="box" Property="Background" Value="#0D9488"/><Setter TargetName="box" Property="BorderBrush" Value="#14B8A6"/><Setter TargetName="mark" Property="Visibility" Value="Visible"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style TargetType="RadioButton">
    <Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="VerticalAlignment" Value="Center"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="RadioButton">
          <StackPanel Orientation="Horizontal" Background="Transparent">
            <Grid Width="17" Height="17" VerticalAlignment="Center">
              <Ellipse x:Name="ring" Stroke="#4B5563" StrokeThickness="1.5" Fill="#161A20"/>
              <Ellipse x:Name="dot" Width="7" Height="7" Fill="#2DD4BF" Visibility="Collapsed"/>
            </Grid>
            <ContentPresenter Margin="8,0,0,0" VerticalAlignment="Center" RecognizesAccessKey="False"/>
          </StackPanel>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="ring" Property="Stroke" Value="#14B8A6"/></Trigger>
            <Trigger Property="IsChecked" Value="True"><Setter TargetName="ring" Property="Stroke" Value="#14B8A6"/><Setter TargetName="dot" Property="Visibility" Value="Visible"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <!-- Nut loc dang the (danh muc phan mem, nhom tinh chinh) -->
  <Style x:Key="Chip" TargetType="RadioButton">
    <Setter Property="Foreground" Value="#AEB5C0"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Margin" Value="0,0,8,8"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="RadioButton">
          <Border x:Name="bd" Background="#1A1E25" BorderBrush="#2A303B" BorderThickness="1" CornerRadius="8" Padding="{TemplateBinding Padding}">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" RecognizesAccessKey="False"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="BorderBrush" Value="#3B4452"/><Setter Property="Foreground" Value="#E5E7EB"/></Trigger>
            <Trigger Property="IsChecked" Value="True"><Setter TargetName="bd" Property="Background" Value="#123A38"/><Setter TargetName="bd" Property="BorderBrush" Value="#14B8A6"/><Setter Property="Foreground" Value="#5EEAD4"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
    <Setter Property="Padding" Value="14,7"/>
  </Style>

  <!-- O nhap -->
  <Style TargetType="TextBox">
    <Setter Property="Background" Value="#161A20"/><Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="BorderBrush" Value="#343B47"/><Setter Property="BorderThickness" Value="1"/>
    <Setter Property="CaretBrush" Value="#E5E7EB"/><Setter Property="SelectionBrush" Value="#14B8A6"/><Setter Property="Padding" Value="8,6"/><Setter Property="VerticalContentAlignment" Value="Center"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="TextBox">
          <Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6">
            <ScrollViewer x:Name="PART_ContentHost" Margin="{TemplateBinding Padding}" Focusable="False" VerticalAlignment="{TemplateBinding VerticalContentAlignment}"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#14B8A6"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.5"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style TargetType="PasswordBox">
    <Setter Property="Background" Value="#161A20"/><Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="BorderBrush" Value="#343B47"/><Setter Property="BorderThickness" Value="1"/>
    <Setter Property="CaretBrush" Value="#E5E7EB"/><Setter Property="Padding" Value="8,6"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="PasswordBox">
          <Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6">
            <ScrollViewer x:Name="PART_ContentHost" Margin="{TemplateBinding Padding}" Focusable="False"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#14B8A6"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style TargetType="ComboBoxItem">
    <Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="Padding" Value="10,6"/><Setter Property="Cursor" Value="Hand"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ComboBoxItem">
          <Border x:Name="bd" Background="Transparent" Padding="{TemplateBinding Padding}" CornerRadius="4"><ContentPresenter/></Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="bd" Property="Background" Value="#2A303B"/></Trigger>
            <Trigger Property="IsSelected" Value="True"><Setter TargetName="bd" Property="Background" Value="#134E4A"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style TargetType="ComboBox">
    <Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="Height" Value="32"/><Setter Property="Cursor" Value="Hand"/><Setter Property="MaxDropDownHeight" Value="340"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ComboBox">
          <Grid>
            <ToggleButton x:Name="tg" Focusable="False" ClickMode="Press" IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
              <ToggleButton.Template>
                <ControlTemplate TargetType="ToggleButton">
                  <Border x:Name="b" Background="#161A20" BorderBrush="#343B47" BorderThickness="1" CornerRadius="6">
                    <Path HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,11,0" Data="M0,0 L4.5,4.5 L9,0" Stroke="#9CA3AF" StrokeThickness="1.5"/>
                  </Border>
                  <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#14B8A6"/></Trigger></ControlTemplate.Triggers>
                </ControlTemplate>
              </ToggleButton.Template>
            </ToggleButton>
            <ContentPresenter x:Name="cp" IsHitTestVisible="False" Margin="10,0,30,0" VerticalAlignment="Center" Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" ContentStringFormat="{TemplateBinding SelectionBoxItemStringFormat}"/>
            <TextBox x:Name="PART_EditableTextBox" Visibility="Hidden" Margin="1,1,28,1" Background="Transparent" BorderThickness="0" Padding="8,0" IsReadOnly="{TemplateBinding IsReadOnly}"/>
            <Popup x:Name="PART_Popup" Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}" AllowsTransparency="True" Focusable="False" PopupAnimation="Fade">
              <Border Background="#1F242D" BorderBrush="#363E4B" BorderThickness="1" CornerRadius="6" Padding="3" Margin="0,3,0,0" MinWidth="{Binding ActualWidth, RelativeSource={RelativeSource TemplatedParent}}" MaxHeight="{TemplateBinding MaxDropDownHeight}">
                <ScrollViewer><ItemsPresenter KeyboardNavigation.DirectionalNavigation="Contained"/></ScrollViewer>
              </Border>
            </Popup>
          </Grid>
          <ControlTemplate.Triggers>
            <Trigger Property="IsEditable" Value="True"><Setter TargetName="PART_EditableTextBox" Property="Visibility" Value="Visible"/><Setter TargetName="cp" Property="Visibility" Value="Hidden"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.5"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Thanh cuon mong -->
  <Style x:Key="ScrollThumb" TargetType="Thumb">
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Thumb">
          <Border x:Name="t" Background="#353C48" CornerRadius="4" Margin="2"/>
          <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="t" Property="Background" Value="#4B5563"/></Trigger></ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="ScrollPage" TargetType="RepeatButton">
    <Setter Property="Focusable" Value="False"/>
    <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RepeatButton"><Border Background="Transparent"/></ControlTemplate></Setter.Value></Setter>
  </Style>
  <Style TargetType="ScrollBar">
    <Setter Property="Background" Value="Transparent"/><Setter Property="Width" Value="10"/><Setter Property="MinWidth" Value="10"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ScrollBar">
          <Grid Background="{TemplateBinding Background}">
            <Track x:Name="PART_Track" IsDirectionReversed="True">
              <Track.DecreaseRepeatButton><RepeatButton Style="{StaticResource ScrollPage}" Command="ScrollBar.PageUpCommand"/></Track.DecreaseRepeatButton>
              <Track.IncreaseRepeatButton><RepeatButton Style="{StaticResource ScrollPage}" Command="ScrollBar.PageDownCommand"/></Track.IncreaseRepeatButton>
              <Track.Thumb><Thumb Style="{StaticResource ScrollThumb}"/></Track.Thumb>
            </Track>
          </Grid>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
    <Style.Triggers>
      <Trigger Property="Orientation" Value="Horizontal">
        <Setter Property="Width" Value="Auto"/><Setter Property="MinWidth" Value="0"/><Setter Property="Height" Value="10"/><Setter Property="MinHeight" Value="10"/>
        <Setter Property="Template">
          <Setter.Value>
            <ControlTemplate TargetType="ScrollBar">
              <Grid Background="{TemplateBinding Background}">
                <Track x:Name="PART_Track" IsDirectionReversed="False">
                  <Track.DecreaseRepeatButton><RepeatButton Style="{StaticResource ScrollPage}" Command="ScrollBar.PageLeftCommand"/></Track.DecreaseRepeatButton>
                  <Track.IncreaseRepeatButton><RepeatButton Style="{StaticResource ScrollPage}" Command="ScrollBar.PageRightCommand"/></Track.IncreaseRepeatButton>
                  <Track.Thumb><Thumb Style="{StaticResource ScrollThumb}"/></Track.Thumb>
                </Track>
              </Grid>
            </ControlTemplate>
          </Setter.Value>
        </Setter>
      </Trigger>
    </Style.Triggers>
  </Style>

  <Style TargetType="ProgressBar">
    <Setter Property="Foreground" Value="#14B8A6"/><Setter Property="Background" Value="#2A303B"/><Setter Property="BorderThickness" Value="0"/><Setter Property="Height" Value="8"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ProgressBar">
          <Grid ClipToBounds="True">
            <Border x:Name="PART_Track" Background="{TemplateBinding Background}" CornerRadius="5"/>
            <Border x:Name="PART_Indicator" Background="{TemplateBinding Foreground}" CornerRadius="5" HorizontalAlignment="Left"/>
            <Border x:Name="Ind" Background="{TemplateBinding Foreground}" CornerRadius="5" Width="70" HorizontalAlignment="Left" Visibility="Collapsed">
              <Border.RenderTransform><TranslateTransform X="-70"/></Border.RenderTransform>
            </Border>
          </Grid>
          <ControlTemplate.Triggers>
            <Trigger Property="IsIndeterminate" Value="True">
              <Setter TargetName="PART_Indicator" Property="Visibility" Value="Collapsed"/>
              <Setter TargetName="Ind" Property="Visibility" Value="Visible"/>
              <Trigger.EnterActions>
                <BeginStoryboard x:Name="sb">
                  <Storyboard RepeatBehavior="Forever">
                    <DoubleAnimation Storyboard.TargetName="Ind" Storyboard.TargetProperty="(UIElement.RenderTransform).(TranslateTransform.X)" From="-70" To="300" Duration="0:0:1.3"/>
                  </Storyboard>
                </BeginStoryboard>
              </Trigger.EnterActions>
              <Trigger.ExitActions><StopStoryboard BeginStoryboardName="sb"/></Trigger.ExitActions>
            </Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style TargetType="ToolTip">
    <Setter Property="Background" Value="#222731"/><Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="BorderBrush" Value="#363E4B"/><Setter Property="Padding" Value="8,5"/>
  </Style>

  <!-- Bang du lieu -->
  <Style TargetType="DataGrid">
    <Setter Property="AutoGenerateColumns" Value="False"/><Setter Property="CanUserAddRows" Value="False"/><Setter Property="CanUserDeleteRows" Value="False"/>
    <Setter Property="IsReadOnly" Value="True"/><Setter Property="HeadersVisibility" Value="Column"/><Setter Property="GridLinesVisibility" Value="Horizontal"/>
    <Setter Property="HorizontalGridLinesBrush" Value="#242932"/><Setter Property="Background" Value="#1A1E25"/><Setter Property="Foreground" Value="#E5E7EB"/>
    <Setter Property="BorderBrush" Value="#262C36"/><Setter Property="BorderThickness" Value="1"/><Setter Property="RowBackground" Value="Transparent"/>
    <Setter Property="RowHeight" Value="32"/><Setter Property="AlternatingRowBackground" Value="#1D2129"/><Setter Property="SelectionMode" Value="Extended"/>
    <Setter Property="EnableRowVirtualization" Value="True"/>
  </Style>
  <Style TargetType="DataGridColumnHeader">
    <Setter Property="Background" Value="#1F242C"/><Setter Property="Foreground" Value="#9CA3AF"/><Setter Property="Padding" Value="8,8"/><Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="BorderBrush" Value="#2A303B"/><Setter Property="BorderThickness" Value="0,0,0,1"/>
  </Style>
  <Style TargetType="DataGridRow">
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Style.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#222833"/></Trigger></Style.Triggers>
  </Style>
  <Style TargetType="DataGridCell">
    <Setter Property="BorderThickness" Value="0"/><Setter Property="Padding" Value="8,0"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="DataGridCell">
          <Border Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}"><ContentPresenter VerticalAlignment="Center"/></Border>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
    <Style.Triggers>
      <Trigger Property="IsSelected" Value="True"><Setter Property="Background" Value="#134E4A"/><Setter Property="Foreground" Value="#F0FDFA"/></Trigger>
    </Style.Triggers>
  </Style>
  <DataTemplate x:Key="CheckCell">
    <CheckBox IsChecked="{Binding Selected, UpdateSourceTrigger=PropertyChanged}" HorizontalAlignment="Center" Margin="0"/>
  </DataTemplate>

  <!-- Trang: an thanh tab, chuyen trang bang menu ben trai -->
  <Style x:Key="PageHost" TargetType="TabControl">
    <Setter Property="ItemContainerStyle"><Setter.Value><Style TargetType="TabItem"><Setter Property="Foreground" Value="#E5E7EB"/></Style></Setter.Value></Setter>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="TabControl">
          <Grid>
            <TabPanel IsItemsHost="True" Visibility="Collapsed"/>
            <ContentPresenter ContentSource="SelectedContent" TextElement.Foreground="#E5E7EB"/>
          </Grid>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <!-- ListBox: nen trong suot ke ca khi bi khoa (mac dinh WPF to trang khi IsEnabled=False) -->
  <Style TargetType="ListBox">
    <Setter Property="Background" Value="Transparent"/><Setter Property="BorderThickness" Value="0"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ListBox">
          <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
            <ScrollViewer Focusable="False" Padding="{TemplateBinding Padding}" HorizontalScrollBarVisibility="{TemplateBinding ScrollViewer.HorizontalScrollBarVisibility}" VerticalScrollBarVisibility="{TemplateBinding ScrollViewer.VerticalScrollBarVisibility}">
              <ItemsPresenter/>
            </ScrollViewer>
          </Border>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <!-- Menu con dang gach chan (Tag = bieu tuong) -->
  <Style x:Key="SubTab" TargetType="TabItem">
    <Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="TabItem">
          <Border x:Name="bd" Padding="2,8,2,9" Margin="0,0,26,0" BorderThickness="0,0,0,2" BorderBrush="Transparent" Background="Transparent">
            <StackPanel x:Name="hd" Orientation="Horizontal" TextElement.Foreground="#9CA3AF">
              <TextBlock x:Name="ic" Text="{TemplateBinding Tag}" FontFamily="Segoe MDL2 Assets" FontSize="14" Margin="0,1,8,0" VerticalAlignment="Center"/>
              <ContentPresenter ContentSource="Header" TextElement.FontSize="13.5" VerticalAlignment="Center"/>
            </StackPanel>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="Tag" Value="{x:Null}"><Setter TargetName="ic" Property="Visibility" Value="Collapsed"/></Trigger>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="hd" Property="TextElement.Foreground" Value="#E5E7EB"/></Trigger>
            <Trigger Property="IsSelected" Value="True"><Setter TargetName="bd" Property="BorderBrush" Value="#14B8A6"/><Setter TargetName="hd" Property="TextElement.Foreground" Value="#2DD4BF"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="SubTabs" TargetType="TabControl">
    <Setter Property="ItemContainerStyle" Value="{StaticResource SubTab}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="TabControl">
          <DockPanel>
            <Border DockPanel.Dock="Top" BorderBrush="#20252D" BorderThickness="0,0,0,1" Margin="0,0,0,14">
              <StackPanel IsItemsHost="True" Orientation="Horizontal"/>
            </Border>
            <ContentPresenter ContentSource="SelectedContent" TextElement.Foreground="#E5E7EB"/>
          </DockPanel>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <!-- Menu con dang nut (trong trang May in) -->
  <Style x:Key="PillTab" TargetType="TabItem">
    <Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="TabItem">
          <Border x:Name="bd" Padding="16,7" Margin="0,0,8,0" MinWidth="140" CornerRadius="6" BorderThickness="1" BorderBrush="#2A303B" Background="#1D2129">
            <ContentPresenter x:Name="cp" ContentSource="Header" HorizontalAlignment="Center" TextElement.Foreground="#C4CAD3"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="BorderBrush" Value="#3B4452"/></Trigger>
            <Trigger Property="IsSelected" Value="True"><Setter TargetName="bd" Property="BorderBrush" Value="#14B8A6"/><Setter TargetName="bd" Property="Background" Value="#123A38"/><Setter TargetName="cp" Property="TextElement.Foreground" Value="#5EEAD4"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="PillTabs" TargetType="TabControl">
    <Setter Property="ItemContainerStyle" Value="{StaticResource PillTab}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="TabControl">
          <DockPanel>
            <StackPanel DockPanel.Dock="Top" IsItemsHost="True" Orientation="Horizontal" Margin="0,0,0,12"/>
            <ContentPresenter ContentSource="SelectedContent" TextElement.Foreground="#E5E7EB"/>
          </DockPanel>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>

  <!-- Menu ben trai -->
  <Style x:Key="NavItem" TargetType="ListBoxItem">
    <Setter Property="Foreground" Value="#AEB5C0"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ListBoxItem">
          <Border x:Name="bd" Background="Transparent" CornerRadius="7" Margin="10,1" Padding="12,9">
            <Grid>
              <Border x:Name="bar" Width="3" CornerRadius="2" Background="#14B8A6" HorizontalAlignment="Left" Margin="-12,-2,0,-2" Visibility="Collapsed"/>
              <ContentPresenter/>
            </Grid>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="Background" Value="#161B22"/><Setter Property="Foreground" Value="#E5E7EB"/></Trigger>
            <Trigger Property="IsSelected" Value="True"><Setter TargetName="bd" Property="Background" Value="#132628"/><Setter Property="Foreground" Value="#2DD4BF"/><Setter TargetName="bar" Property="Visibility" Value="Visible"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <!-- The goi toi uu tu dong -->
  <Style x:Key="PresetItem" TargetType="ListBoxItem">
    <Setter Property="Foreground" Value="#E5E7EB"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/><Setter Property="HorizontalContentAlignment" Value="Stretch"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="ListBoxItem">
          <Border x:Name="bd" Background="#1A1E25" BorderBrush="#262C36" BorderThickness="1" CornerRadius="8" Margin="0,0,0,10" Padding="16,14">
            <ContentPresenter/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="BorderBrush" Value="#3B4452"/></Trigger>
            <Trigger Property="IsSelected" Value="True"><Setter TargetName="bd" Property="BorderBrush" Value="#14B8A6"/><Setter TargetName="bd" Property="Background" Value="#142527"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
</ResourceDictionary>
'@
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="LAWindows – Dọn dẹp &amp; Tối ưu Windows" Width="1340" Height="830" MinWidth="1000" MinHeight="600"
        WindowStartupLocation="CenterScreen" Background="#12151B" Foreground="#E5E7EB" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
  <Grid Background="#12151B">
    <Grid.ColumnDefinitions><ColumnDefinition Width="236"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>

    <!-- ================= Menu ben trai ================= -->
    <Border Background="#0D1015" BorderBrush="#1A1F27" BorderThickness="0,0,1,0">
      <DockPanel>
        <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="20,22,16,18">
          <Border Width="42" Height="42" CornerRadius="10">
            <Image Name="HeaderLogo" RenderOptions.BitmapScalingMode="HighQuality"/>
          </Border>
          <StackPanel Margin="12,0,0,0" VerticalAlignment="Center">
            <TextBlock Text="LAWindows" FontSize="20" FontWeight="Bold" Foreground="#2DD4BF"/>
            <TextBlock Name="SubTitle" Foreground="#6B7280" FontSize="11.5"/>
            <Button Name="SideUpdateBtn" Visibility="Collapsed" HorizontalAlignment="Left" Margin="0,5,0,0" Cursor="Hand" ToolTip="Bấm để xem có gì mới và cập nhật">
              <Button.Template>
                <ControlTemplate TargetType="Button">
                  <Border Name="Bd" Background="#14B8A6" CornerRadius="9" Padding="8,2,9,3">
                    <StackPanel Orientation="Horizontal">
                      <TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE896;" FontSize="10" Foreground="White" VerticalAlignment="Center" Margin="0,1,5,0"/>
                      <ContentPresenter TextElement.Foreground="White" TextElement.FontSize="11" TextElement.FontWeight="SemiBold" VerticalAlignment="Center"/>
                    </StackPanel>
                  </Border>
                  <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#0D9488"/></Trigger></ControlTemplate.Triggers>
                </ControlTemplate>
              </Button.Template>
            </Button>
          </StackPanel>
        </StackPanel>
        <Border DockPanel.Dock="Top" Height="1" Background="#1A1F27" Margin="18,0,18,12"/>
        <StackPanel DockPanel.Dock="Bottom" Margin="16,8,16,16">
          <Border Height="1" Background="#1A1F27" Margin="0,0,0,12"/>
          <Border CornerRadius="15" Background="#161A21" BorderBrush="#262C36" BorderThickness="1" Padding="11,6">
            <StackPanel Orientation="Horizontal">
              <Ellipse Name="AdminDot" Width="8" Height="8" Fill="#22C55E" VerticalAlignment="Center"/>
              <TextBlock Name="AdminInfo" Margin="8,0,0,0" FontSize="12" Foreground="#AEB5C0" TextTrimming="CharacterEllipsis"/>
            </StackPanel>
          </Border>
          <Grid Margin="0,8,0,0">
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="8"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <Border CornerRadius="13" Background="#161A21" BorderBrush="#262C36" BorderThickness="1" Padding="2">
              <UniformGrid Columns="2">
                <Button Name="ThemeLightBtn" Style="{StaticResource SegBtn}" FontFamily="Segoe MDL2 Assets" FontSize="13" Content="&#xE706;" ToolTip="Giao diện Sáng"/>
                <Button Name="ThemeDarkBtn" Style="{StaticResource SegBtn}" FontFamily="Segoe MDL2 Assets" FontSize="13" Content="&#xE708;" ToolTip="Giao diện Tối"/>
              </UniformGrid>
            </Border>
            <Border Grid.Column="2" CornerRadius="13" Background="#161A21" BorderBrush="#262C36" BorderThickness="1" Padding="2">
              <UniformGrid Columns="2">
                <Button Name="LangViBtn" Style="{StaticResource SegBtn}" Content="VI"/>
                <Button Name="LangEnBtn" Style="{StaticResource SegBtn}" Content="EN"/>
              </UniformGrid>
            </Border>
          </Grid>
          <TextBlock Name="SysInfo" Foreground="#6B7280" FontSize="11" Margin="4,10,0,0" TextWrapping="Wrap"/>
          <TextBlock Foreground="#6B7280" FontSize="11" Margin="4,4,0,0">Phát triển bởi <Hyperlink NavigateUri="https://linhanhdigital.com" ToolTip="linhanhdigital.com">Linh Anh Digital</Hyperlink></TextBlock>
        </StackPanel>
        <ListBox Name="NavList" Background="Transparent" BorderThickness="0" ItemContainerStyle="{StaticResource NavItem}" ScrollViewer.HorizontalScrollBarVisibility="Disabled">
          <ListBoxItem Tag="PageDash"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource NavIcon}" Text="&#xE80F;"/><TextBlock Text="Tổng quan"/></StackPanel></ListBoxItem>
          <ListBoxItem Tag="PageClean"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource NavIcon}" Text="&#xE74D;"/><TextBlock Text="Dọn dẹp"/></StackPanel></ListBoxItem>
          <ListBoxItem Tag="PageOpt"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource NavIcon}" Text="&#xE945;"/><TextBlock Text="Tối ưu"/></StackPanel></ListBoxItem>
          <ListBoxItem Tag="PageApps"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource NavIcon}" Text="&#xE71D;"/><TextBlock Text="Thư viện phần mềm"/></StackPanel></ListBoxItem>
          <ListBoxItem Tag="PageFix"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource NavIcon}" Text="&#xE90F;"/><TextBlock Text="Sửa lỗi"/></StackPanel></ListBoxItem>
          <ListBoxItem Tag="PageMaint"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource NavIcon}" Text="&#xE777;"/><TextBlock Text="Sao lưu &amp; khôi phục"/></StackPanel></ListBoxItem>
          <ListBoxItem Tag="PageSetup"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource NavIcon}" Text="&#xE713;"/><TextBlock Text="Thiết lập"/></StackPanel></ListBoxItem>
          <ListBoxItem Tag="PageLog"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource NavIcon}" Text="&#xE8A5;"/><TextBlock Text="Nhật ký"/></StackPanel></ListBoxItem>
          <ListBoxItem Tag="PageAbout"><StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource NavIcon}" Text="&#xE946;"/><TextBlock Text="Giới thiệu"/></StackPanel></ListBoxItem>
        </ListBox>
      </DockPanel>
    </Border>

    <!-- ================= Noi dung ================= -->
    <DockPanel Grid.Column="1">
      <DockPanel DockPanel.Dock="Top" Margin="28,20,26,12">
        <Button Name="UpdateBanner" DockPanel.Dock="Right" Visibility="Collapsed" Style="{StaticResource Primary}" Margin="0" VerticalAlignment="Center" ToolTip="Tải và cài bản mới từ GitHub"/>
        <StackPanel>
          <TextBlock Name="PageTitle" Text="Tổng quan" FontSize="22" FontWeight="SemiBold" Foreground="#F3F4F6"/>
          <TextBlock Name="PageSub" Foreground="#8B95A3" Margin="0,3,0,0"/>
        </StackPanel>
      </DockPanel>

      <Border DockPanel.Dock="Bottom" Background="#0F1217" BorderBrush="#1A1F27" BorderThickness="0,1,0,0" Padding="22,7">
        <DockPanel>
          <Button Name="CancelButton" DockPanel.Dock="Right" Content="Dừng" IsEnabled="False" Margin="10,0,0,0" Padding="14,3"/>
          <ProgressBar Name="Progress" DockPanel.Dock="Right" Width="220" Height="6" Visibility="Collapsed" VerticalAlignment="Center"/>
          <TextBlock Name="StatusText" Text="Sẵn sàng" VerticalAlignment="Center" Foreground="#9CA3AF" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
      </Border>

      <TabControl Name="Tabs" Style="{StaticResource PageHost}" Margin="28,0,26,12">

        <!-- ======================= DASHBOARD ======================= -->
        <TabItem Name="PageDash">
          <TabControl Name="SubDash" Style="{StaticResource SubTabs}">
            <TabItem Name="TabDash" Header="Tổng quan" Tag="&#xE80F;">
              <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel Margin="0,0,6,6">
                  <!-- Diem suc khoe -->
                  <Border Style="{StaticResource Panel}" Padding="18,14">
                    <DockPanel>
                      <Grid DockPanel.Dock="Left" Width="70" Height="70" Margin="0,0,18,0">
                        <Ellipse Stroke="#262C36" StrokeThickness="6"/>
                        <Ellipse Name="HomeRing" Stroke="#374151" StrokeThickness="6"/>
                        <TextBlock Name="HomeScore" Text="–" FontSize="24" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                      </Grid>
                      <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button Name="HomeOptimizeBtn" Style="{StaticResource Primary}" Padding="16,8"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE945;" Margin="0,1,8,0"/><TextBlock Text="Tối ưu 1 chạm"/></StackPanel></Button>
                        <Button Name="HomeDetailBtn" Content="Xem chi tiết"/>
                        <Button Name="HomeRefreshBtn" Margin="0"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE72C;" Margin="0,1,8,0"/><TextBlock Text="Tải lại"/></StackPanel></Button>
                      </StackPanel>
                      <StackPanel VerticalAlignment="Center">
                        <TextBlock Name="HomeLevel" Text="Đang kiểm tra máy…" FontSize="17" FontWeight="SemiBold"/>
                        <TextBlock Name="HomeSummary" Style="{StaticResource Hint}" Margin="0,4,12,0"/>
                      </StackPanel>
                    </DockPanel>
                  </Border>

                  <!-- CPU / RAM / GPU -->
                  <Grid Margin="0,12,0,0">
                    <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition/><ColumnDefinition/></Grid.ColumnDefinitions>
                    <Border Style="{StaticResource Panel}" Margin="0,0,12,0">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE950;"/><TextBlock Text="CPU" Style="{StaticResource H2}"/></StackPanel>
                        <TextBlock Name="DashCpuName" Style="{StaticResource Hint}" TextWrapping="NoWrap" TextTrimming="CharacterEllipsis" Margin="0,14,0,14" Text="–"/>
                        <ProgressBar Name="DashCpuBar" Height="10" Maximum="100"/>
                        <DockPanel Margin="0,12,0,0">
                          <TextBlock Name="DashCpuDetail" DockPanel.Dock="Right" Style="{StaticResource Hint}" VerticalAlignment="Bottom"/>
                          <TextBlock Name="DashCpuPct" Text="–" FontSize="18" FontWeight="SemiBold"/>
                        </DockPanel>
                      </StackPanel>
                    </Border>
                    <Border Grid.Column="1" Style="{StaticResource Panel}" Margin="0,0,12,0">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE964;"/><TextBlock Text="RAM" Style="{StaticResource H2}"/></StackPanel>
                        <TextBlock Name="DashRamName" Style="{StaticResource Hint}" TextWrapping="NoWrap" TextTrimming="CharacterEllipsis" Margin="0,14,0,14" Text="–"/>
                        <ProgressBar Name="DashRamBar" Height="10" Maximum="100"/>
                        <DockPanel Margin="0,12,0,0">
                          <TextBlock Name="DashRamDetail" DockPanel.Dock="Right" Style="{StaticResource Hint}" VerticalAlignment="Bottom"/>
                          <TextBlock Name="DashRamPct" Text="–" FontSize="18" FontWeight="SemiBold"/>
                        </DockPanel>
                      </StackPanel>
                    </Border>
                    <Border Grid.Column="2" Style="{StaticResource Panel}">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE7F4;"/><TextBlock Text="GPU" Style="{StaticResource H2}"/></StackPanel>
                        <TextBlock Name="DashGpuName" Style="{StaticResource Hint}" TextWrapping="NoWrap" TextTrimming="CharacterEllipsis" Margin="0,14,0,14" Text="–"/>
                        <ProgressBar Name="DashGpuBar" Height="10" Maximum="100"/>
                        <DockPanel Margin="0,12,0,0">
                          <TextBlock Name="DashGpuDetail" DockPanel.Dock="Right" Style="{StaticResource Hint}" VerticalAlignment="Bottom"/>
                          <TextBlock Name="DashGpuPct" Text="–" FontSize="18" FontWeight="SemiBold"/>
                        </DockPanel>
                      </StackPanel>
                    </Border>
                  </Grid>

                  <!-- May tinh / He dieu hanh / Mang -->
                  <Grid Margin="0,12,0,0">
                    <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition/><ColumnDefinition/></Grid.ColumnDefinitions>
                    <Border Name="DashPcCard" Style="{StaticResource Panel}" Margin="0,0,12,0">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,16"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE770;"/><TextBlock Text="Máy tính" Style="{StaticResource H2}"/></StackPanel>
                        <Grid>
                          <Grid.ColumnDefinitions><ColumnDefinition Width="78"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                          <Grid.RowDefinitions><RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/></Grid.RowDefinitions>
                          <TextBlock Style="{StaticResource Lbl}" Text="Tên máy"/><TextBlock Name="DashPcName" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                          <TextBlock Grid.Row="1" Style="{StaticResource Lbl}" Text="Hãng"/><TextBlock Name="DashMaker" Grid.Row="1" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                          <TextBlock Grid.Row="2" Style="{StaticResource Lbl}" Text="Model"/><TextBlock Name="DashModel" Grid.Row="2" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                          <Button Grid.Row="2" Grid.Column="2" Style="{StaticResource IconBtn}" Content="&#xE8C8;" Tag="DashModel" ToolTip="Chép" VerticalAlignment="Top"/>
                          <TextBlock Grid.Row="3" Style="{StaticResource Lbl}" Text="Bo mạch"/><TextBlock Name="DashBoard" Grid.Row="3" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                          <Button Grid.Row="3" Grid.Column="2" Style="{StaticResource IconBtn}" Content="&#xE8C8;" Tag="DashBoard" ToolTip="Chép" VerticalAlignment="Top"/>
                          <TextBlock Grid.Row="4" Style="{StaticResource Lbl}" Text="Serial"/><TextBlock Name="DashSerial" Grid.Row="4" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                          <Button Grid.Row="4" Grid.Column="2" Style="{StaticResource IconBtn}" Content="&#xE8C8;" Tag="DashSerial" ToolTip="Chép" VerticalAlignment="Top"/>
                          <TextBlock Grid.Row="5" Style="{StaticResource Lbl}" Text="BIOS"/><TextBlock Name="DashBios" Grid.Row="5" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                        </Grid>
                        <Button Name="DashDriverBtn" Style="{StaticResource Primary}" Margin="0,12,0,0" Padding="12,9" ToolTip="Mở trang tải driver của hãng (Dell, Lenovo theo số serial; hãng khác theo model)">
                          <StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE721;" Margin="0,1,8,0"/><TextBlock Text="Tìm driver"/></StackPanel>
                        </Button>
                      </StackPanel>
                    </Border>
                    <Border Grid.Column="1" Style="{StaticResource Panel}" Margin="0,0,12,0">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,16"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE7C4;"/><TextBlock Text="Hệ điều hành" Style="{StaticResource H2}"/></StackPanel>
                        <TextBlock Name="DashOsName" FontSize="14.5" Margin="0,0,0,14" TextWrapping="Wrap" Text="–"/>
                        <Grid>
                          <Grid.ColumnDefinitions><ColumnDefinition Width="86"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                          <Grid.RowDefinitions><RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/></Grid.RowDefinitions>
                          <TextBlock Style="{StaticResource Lbl}" Text="Phiên bản"/><TextBlock Name="DashOsVer" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                          <TextBlock Grid.Row="1" Style="{StaticResource Lbl}" Text="Ngày cài"/><TextBlock Name="DashOsInstall" Grid.Row="1" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                          <TextBlock Grid.Row="2" Style="{StaticResource Lbl}" Text="Thời gian bật"/><TextBlock Name="DashUptime" Grid.Row="2" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                          <TextBlock Grid.Row="3" Style="{StaticResource Lbl}" Text="Kiến trúc"/><TextBlock Name="DashOsArch" Grid.Row="3" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                          <TextBlock Grid.Row="4" Style="{StaticResource Lbl}" Text="Người dùng"/><TextBlock Name="DashUser" Grid.Row="4" Grid.Column="1" Style="{StaticResource Val}" Text="–"/>
                        </Grid>
                      </StackPanel>
                    </Border>
                    <Border Grid.Column="2" Style="{StaticResource Panel}">
                      <DockPanel>
                        <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,14"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE968;"/><TextBlock Text="Mạng" Style="{StaticResource H2}"/></StackPanel>
                        <ScrollViewer VerticalScrollBarVisibility="Auto" MaxHeight="300"><StackPanel Name="DashNetPanel"/></ScrollViewer>
                      </DockPanel>
                    </Border>
                  </Grid>

                  <!-- O cung -->
                  <Border Style="{StaticResource Panel}" Margin="0,12,0,0">
                    <StackPanel>
                      <StackPanel Orientation="Horizontal" Margin="0,0,0,14"><TextBlock Style="{StaticResource CardIcon}" Text="&#xEDA2;"/><TextBlock Text="Ổ cứng" Style="{StaticResource H2}"/></StackPanel>
                      <UniformGrid Name="DashDiskPanel" Columns="2"/>
                    </StackPanel>
                  </Border>
                </StackPanel>
              </ScrollViewer>
            </TabItem>

            <TabItem Name="TabHome" Header="Sức khỏe máy" Tag="&#xE95E;">
              <DockPanel>
                <TextBlock DockPanel.Dock="Top" Style="{StaticResource Hint}" Margin="0,0,0,10" Text="Điểm máy (0–100) chấm theo file rác, ổ hệ thống, chương trình khởi động, RAM, loại ổ đĩa và thời gian chưa khởi động lại. Bấm Đi tới để xử lý từng mục."/>
                <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,8,0,0" Text="Tối ưu 1 chạm chỉ làm việc an toàn: dọn các mục rác được chọn sẵn ở trang Dọn rác, xóa bộ nhớ đệm DNS và thu gọn RAM khi RAM gần đầy. Không gỡ phần mềm, không đổi cài đặt Windows."/>
                <DataGrid Name="HomeGrid" SelectionMode="Single" RowHeight="NaN" MinRowHeight="36">
                  <DataGrid.Columns>
                    <DataGridTextColumn Header="Hạng mục" Binding="{Binding Name}" Width="150"/>
                    <DataGridTextColumn Header="Hiện trạng" Binding="{Binding Description}" Width="1.3*"/>
                    <DataGridTemplateColumn Header="Đánh giá" Width="95">
                      <DataGridTemplateColumn.CellTemplate><DataTemplate><TextBlock Text="{Binding Status}" Style="{StaticResource LevelText}" VerticalAlignment="Center"/></DataTemplate></DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTemplateColumn Header="Gợi ý" Width="2*">
                      <DataGridTemplateColumn.CellTemplate><DataTemplate><TextBlock Text="{Binding Extra}" TextWrapping="Wrap" Foreground="#C4CAD3" Margin="0,4" VerticalAlignment="Center"/></DataTemplate></DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTemplateColumn Header="" Width="84">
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

            <TabItem Name="TabSys" Header="Báo cáo chi tiết" Tag="&#xE9F9;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                  <Button Name="SysRefreshBtn" Content="Làm mới" Style="{StaticResource Primary}"/>
                  <Button Name="SysSaveBtn" Content="Lưu báo cáo…"/>
                  <TextBlock Name="SysSummary" Style="{StaticResource Summary}"/>
                </WrapPanel>
                <Border DockPanel.Dock="Bottom" Style="{StaticResource Panel}" Padding="14,10" Margin="0,10,0,0" MaxHeight="170">
                  <DockPanel>
                    <TextBlock DockPanel.Dock="Top" Text="Gợi ý cho máy này" FontWeight="SemiBold" Margin="0,0,0,6"/>
                    <ScrollViewer VerticalScrollBarVisibility="Auto"><TextBlock Name="SysAdvice" TextWrapping="Wrap" Foreground="#C4CAD3" LineHeight="20"/></ScrollViewer>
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
          </TabControl>
        </TabItem>

        <!-- ======================= DON DEP ======================= -->
        <TabItem Name="PageClean">
          <TabControl Name="SubClean" Style="{StaticResource SubTabs}">
            <TabItem Name="TabClean" Header="Dọn rác" Tag="&#xE74D;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                  <Button Name="CleanScanBtn" Content="1. Quét (xem trước)" Style="{StaticResource Primary}"/>
                  <Button Name="CleanRunBtn" Content="2. Dọn dẹp mục đã chọn" Style="{StaticResource Danger}"/>
                  <Button Name="CleanDefaultBtn" Content="Chọn mặc định"/>
                  <Button Name="CleanAllBtn" Content="Chọn tất cả"/>
                  <Button Name="CleanNoneBtn" Content="Bỏ chọn"/>
                  <Button Name="ScheduleBtn" Content="⏰ Lên lịch tự động…"/>
                  <TextBlock Name="CleanSummary" Style="{StaticResource Summary}"/>
                </WrapPanel>
                <TextBlock Name="ScheduleInfo" DockPanel.Dock="Top" Foreground="#9CA3AF" Margin="2,0,0,10"/>
                <Border DockPanel.Dock="Bottom" Style="{StaticResource Panel}" Padding="12,8" Margin="0,10,0,0">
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

            <TabItem Name="TabDisk" Header="Dung lượng" Tag="&#xEDA2;">
              <DockPanel>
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
                    <DataGridTextColumn Header="Thư mục / file" Binding="{Binding Name, Mode=OneWay}" Width="*"/>
                    <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="120"/>
                    <DataGridTemplateColumn Header="Tỷ lệ" Width="200" SortMemberPath="Size">
                      <DataGridTemplateColumn.CellTemplate>
                        <DataTemplate>
                          <Grid>
                            <ProgressBar Value="{Binding Version}" Maximum="100" Height="16" Background="#232832"/>
                            <TextBlock Text="{Binding Extra}" HorizontalAlignment="Center" VerticalAlignment="Center" FontSize="11"/>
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

            <TabItem Name="TabDup" Header="File trùng &amp; lớn" Tag="&#xE8C8;">
              <DockPanel>
                <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                  <Button Name="DupBrowseBtn" Content="Chọn thư mục..." DockPanel.Dock="Left"/>
                  <Button Name="DupScanBtn" Content="Quét" Style="{StaticResource Primary}" DockPanel.Dock="Right" Margin="8,0,0,0"/>
                  <TextBox Name="DupPath"/>
                </DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,4,0,10">
                  <RadioButton Name="DupModeDup" Content="Tìm file trùng lặp" IsChecked="True" GroupName="dupmode" Margin="0,0,18,6"/>
                  <RadioButton Name="DupModeLarge" Content="Tìm file lớn nhất" GroupName="dupmode" Margin="0,0,18,6"/>
                  <RadioButton Name="DupModeProj" Content="Dự án lập trình cũ (node__modules, target, .venv…)" GroupName="dupmode" Margin="0,0,18,6"
                               ToolTip="Thư mục thư viện / build của dự án lâu không sửa. Xóa đi thì lần sau chỉ cần chạy lại npm install, cargo build…"/>
                  <TextBlock Text="Bỏ qua file nhỏ hơn (MB):" VerticalAlignment="Center" Margin="0,0,6,6"/>
                  <TextBox Name="DupMinMB" Text="1" Width="60" Margin="0,0,16,6"/>
                  <CheckBox Name="DupSkipSys" Content="Bỏ qua Windows, Program Files, ProgramData, AppData" IsChecked="True" Margin="0,0,0,6"/>
                </WrapPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                  <Button Name="DupAutoBtn" Content="Tự chọn bản thừa (giữ bản cũ nhất)"/>
                  <Button Name="DupNoneBtn" Content="Bỏ chọn"/>
                  <Button Name="DupDeleteBtn" Content="Xóa đã chọn (vào Thùng rác)" Style="{StaticResource Danger}"/>
                  <Button Name="DupOpenBtn" Content="Mở vị trí file"/>
                  <TextBlock Name="DupSummary" Style="{StaticResource Summary}"/>
                </WrapPanel>
                <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,10,0,0"
                           Text="So sánh bằng nội dung (SHA-256), không chỉ theo tên. Không cho xóa hết mọi bản trong một nhóm. File OneDrive chỉ có trên mây được bỏ qua để không bị tải về. Nhấp đúp để mở vị trí file."/>
                <DataGrid Name="DupGrid">
                  <DataGrid.Columns>
                    <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
                    <DataGridTextColumn Header="Nhóm" Binding="{Binding Group}" Width="65"/>
                    <DataGridTextColumn Header="Tên file" Binding="{Binding Name, Mode=OneWay}" Width="*"/>
                    <DataGridTextColumn Header="Thư mục" Binding="{Binding Path, Mode=OneWay}" Width="2*"/>
                    <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="100"/>
                    <DataGridTextColumn Header="Sửa lần cuối" Binding="{Binding Extra}" SortMemberPath="SortKey" Width="125"/>
                    <DataGridTextColumn Header="Kết quả" Binding="{Binding Status}" Width="90"/>
                  </DataGrid.Columns>
                </DataGrid>
              </DockPanel>
            </TabItem>

            <TabItem Name="TabBroken" Header="Lối tắt &amp; mục hỏng" Tag="&#xE71B;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                  <Button Name="BrkScanBtn" Content="Quét lại" Style="{StaticResource Primary}"/>
                  <Button Name="BrkAllBtn" Content="Chọn tất cả"/>
                  <Button Name="BrkNoneBtn" Content="Bỏ chọn"/>
                  <Button Name="BrkDeleteBtn" Content="Xóa mục đã chọn" Style="{StaticResource Danger}"/>
                  <Button Name="BrkOpenBtn" Content="Mở vị trí"/>
                  <TextBlock Name="BrkSummary" Style="{StaticResource Summary}"/>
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

            <TabItem Name="TabDrivers" Header="Windows &amp; driver cũ" Tag="&#xE964;">
              <DockPanel>
                <WrapPanel Name="DeepPanel" DockPanel.Dock="Top"/>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                  <Button Name="DrvScanBtn" Content="Quét kho driver" Style="{StaticResource Primary}"/>
                  <Button Name="DrvOldBtn" Content="Chọn bản cũ"/>
                  <Button Name="DrvNoneBtn" Content="Bỏ chọn"/>
                  <Button Name="DrvDeleteBtn" Content="Xóa driver đã chọn" Style="{StaticResource Danger}"/>
                  <CheckBox Name="DrvShowAll" Content="Hiện cả driver đang dùng" Margin="8,0,14,0"/>
                  <TextBlock Name="DrvSummary" Style="{StaticResource Summary}" Text="Bấm Quét kho driver để tìm bản cũ (mất 10–30 giây)."/>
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
                    <DataGridTextColumn Header="Ngày" Binding="{Binding Extra}" SortMemberPath="SortKey" Width="90"/>
                    <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="95"/>
                    <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="150"/>
                  </DataGrid.Columns>
                </DataGrid>
              </DockPanel>
            </TabItem>
          </TabControl>
        </TabItem>

        <!-- ======================= TOI UU ======================= -->
        <TabItem Name="PageOpt">
          <TabControl Name="SubOpt" Style="{StaticResource SubTabs}">
            <TabItem Name="TabAuto" Header="Tự động" Tag="&#xE945;">
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="5*"/><ColumnDefinition Width="7*"/></Grid.ColumnDefinitions>
                <ListBox Name="PresetList" Background="Transparent" BorderThickness="0" ItemContainerStyle="{StaticResource PresetItem}" ScrollViewer.HorizontalScrollBarVisibility="Disabled">
                  <ListBox.ItemTemplate>
                    <DataTemplate>
                      <DockPanel>
                        <TextBlock DockPanel.Dock="Left" Text="{Binding Kind}" FontFamily="Segoe MDL2 Assets" FontSize="19" Foreground="#2DD4BF" Margin="0,1,14,0" VerticalAlignment="Top"/>
                        <StackPanel>
                          <TextBlock Text="{Binding Name}" FontSize="14.5" FontWeight="SemiBold"/>
                          <TextBlock Text="{Binding Description}" Foreground="#8B95A3" TextTrimming="CharacterEllipsis" Margin="0,5,0,5"/>
                          <TextBlock Text="{Binding Extra}" Foreground="#6B7280" FontSize="12"/>
                        </StackPanel>
                      </DockPanel>
                    </DataTemplate>
                  </ListBox.ItemTemplate>
                </ListBox>
                <Border Grid.Column="1" Style="{StaticResource Panel}" Margin="14,0,0,0" VerticalAlignment="Top">
                  <StackPanel>
                    <DockPanel>
                      <Button Name="AutoRunBtn" DockPanel.Dock="Right" Style="{StaticResource Primary}" Margin="0" Padding="18,8">
                        <StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE768;" Margin="0,1,8,0"/><TextBlock Text="Bắt đầu"/></StackPanel>
                      </Button>
                      <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                        <TextBlock Name="AutoIcon" FontFamily="Segoe MDL2 Assets" FontSize="18" Foreground="#2DD4BF" Margin="0,2,12,0" VerticalAlignment="Center"/>
                        <TextBlock Name="AutoTitle" FontSize="18" FontWeight="SemiBold" VerticalAlignment="Center"/>
                      </StackPanel>
                    </DockPanel>
                    <TextBlock Name="AutoDesc" TextWrapping="Wrap" Foreground="#C4CAD3" Margin="0,12,0,8" LineHeight="20"/>
                    <TextBlock Name="AutoMeta" Foreground="#6B7280" FontSize="12" Margin="0,0,0,12"/>
                    <Border BorderBrush="#262C36" BorderThickness="1" CornerRadius="8" Padding="4,2">
                      <ItemsControl Name="AutoSteps">
                        <ItemsControl.ItemTemplate>
                          <DataTemplate>
                            <Border BorderBrush="#232832" BorderThickness="0,0,0,1" Padding="10,9">
                              <DockPanel>
                                <TextBlock DockPanel.Dock="Right" Text="{Binding Group}" Foreground="#8B95A3" FontSize="12" VerticalAlignment="Center" Margin="12,0,0,0" ToolTip="{Binding Extra}"/>
                                <CheckBox DockPanel.Dock="Left" IsChecked="{Binding Selected, UpdateSourceTrigger=PropertyChanged}" Margin="0,0,12,0"/>
                                <TextBlock DockPanel.Dock="Left" Text="{Binding Status}" Width="22" FontSize="14" VerticalAlignment="Center" Foreground="{Binding Kind}"/>
                                <TextBlock Text="{Binding Name}" VerticalAlignment="Center" TextTrimming="CharacterEllipsis" ToolTip="{Binding Name}"/>
                              </DockPanel>
                            </Border>
                          </DataTemplate>
                        </ItemsControl.ItemTemplate>
                      </ItemsControl>
                    </Border>
                    <DockPanel Margin="0,14,0,0">
                      <TextBlock Name="AutoSummary" DockPanel.Dock="Right" Style="{StaticResource Summary}"/>
                      <CheckBox Name="AutoRestore" Content="Tạo điểm khôi phục trước khi chạy" IsChecked="True"/>
                    </DockPanel>
                    <TextBlock Style="{StaticResource Hint}" FontSize="12" Margin="0,10,0,0" Text="Mọi tinh chỉnh trong gói đều hoàn tác được ở tab Tinh chỉnh; dịch vụ đã tắt khôi phục được ở tab Dịch vụ &amp; Windows Update. Bỏ tick bước bạn không muốn làm."/>
                  </StackPanel>
                </Border>
              </Grid>
            </TabItem>

            <TabItem Name="TabTweaks" Header="Tinh chỉnh" Tag="&#xE713;">
              <DockPanel>
                <WrapPanel Name="TweakFilters" DockPanel.Dock="Top" Margin="0,0,0,4"/>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                  <Button Name="TweakRecBtn" Content="Chọn mục khuyên dùng ★"/>
                  <Button Name="TweakLowBtn" Content="Chọn gợi ý cho máy yếu" ToolTip="Giảm hiệu ứng, không cho ứng dụng chạy ngầm, tắt Widgets…"/>
                  <Button Name="TweakNoneBtn" Content="Bỏ chọn"/>
                  <Button Name="TweakApplyBtn" Content="Áp dụng mục đã chọn" Style="{StaticResource Primary}"/>
                  <Button Name="TweakRevertBtn" Content="Hoàn tác mục đã chọn"/>
                  <Button Name="TweakRefreshBtn" Content="Kiểm tra lại trạng thái"/>
                  <CheckBox Name="TweakRestore" Content="Tạo điểm khôi phục trước khi áp dụng" IsChecked="True" Margin="8,0,0,0"/>
                </WrapPanel>
                <Border DockPanel.Dock="Bottom" Style="{StaticResource Panel}" Padding="12,8" Margin="0,10,0,0">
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

            <TabItem Name="TabStartup" Header="Khởi động" Tag="&#xE7E8;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                  <Button Name="StartDisableBtn" Content="Tắt khởi động cùng Windows" Style="{StaticResource Primary}"/>
                  <Button Name="StartEnableBtn" Content="Bật lại"/>
                  <Button Name="StartDeleteBtn" Content="Xóa mục"/>
                  <Button Name="StartOpenBtn" Content="Mở vị trí file"/>
                  <Button Name="StartRefreshBtn" Content="Làm mới"/>
                </WrapPanel>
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

            <TabItem Name="TabSvc" Header="Dịch vụ &amp; Windows Update" Tag="&#xE912;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top">
                  <Border Style="{StaticResource Card}" Width="430">
                    <StackPanel>
                      <TextBlock Text="Tạm dừng Windows Update" Style="{StaticResource H2}" HorizontalAlignment="Left"/>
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
                  <TextBlock Name="SvcSummary" Style="{StaticResource Summary}"/>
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

            <TabItem Name="TabProc" Header="Tiến trình" Tag="&#xE9D9;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                  <Button Name="ProcRefreshBtn" Content="Làm mới" Style="{StaticResource Primary}"/>
                  <Button Name="ProcEndBtn" Content="Đóng chương trình đã chọn" Style="{StaticResource Danger}"/>
                  <Button Name="ProcTrimBtn" Content="🧠 Giải phóng RAM"/>
                  <Button Name="ProcOpenBtn" Content="Mở vị trí file"/>
                  <CheckBox Name="ProcAuto" Content="Tự làm mới mỗi 5 giây" Margin="6,0,14,0"/>
                </WrapPanel>
                <Border DockPanel.Dock="Top" Style="{StaticResource Panel}" Padding="14,10" Margin="0,0,0,10">
                  <DockPanel>
                    <TextBlock Name="ProcRamText" DockPanel.Dock="Top" FontWeight="SemiBold" Margin="0,0,0,8" Text="RAM"/>
                    <ProgressBar Name="ProcRamBar" Height="10" Maximum="100"/>
                  </DockPanel>
                </Border>
                <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,8,0,0" Text="Dòng chữ xám là chương trình hệ thống, không đóng được. Giải phóng RAM thu gọn bộ nhớ của chương trình chạy nền; Windows sẽ nạp lại khi cần nên hiệu quả chỉ tạm thời. Cách bền vững: đóng chương trình không dùng và tắt bớt chương trình khởi động."/>
                <DataGrid Name="ProcGrid">
                  <DataGrid.RowStyle>
                    <Style TargetType="DataGridRow" BasedOn="{StaticResource {x:Type DataGridRow}}"><Style.Triggers>
                      <DataTrigger Binding="{Binding Status}" Value="Hệ thống"><Setter Property="Foreground" Value="#6B7280"/></DataTrigger>
                      <DataTrigger Binding="{Binding Status}" Value="Không phản hồi"><Setter Property="Foreground" Value="#F87171"/></DataTrigger>
                    </Style.Triggers></Style>
                  </DataGrid.RowStyle>
                  <DataGrid.Columns>
                    <DataGridTemplateColumn Header="" Width="36" CellTemplate="{StaticResource CheckCell}"/>
                    <DataGridTextColumn Header="Chương trình" Binding="{Binding Name}" Width="2*"/>
                    <DataGridTextColumn Header="Tên tiến trình" Binding="{Binding Kind}" Width="*"/>
                    <DataGridTextColumn Header="Số tiến trình" Binding="{Binding Count}" Width="90"/>
                    <DataGridTextColumn Header="RAM" Binding="{Binding SizeText}" SortMemberPath="Size" Width="95"/>
                    <DataGridTextColumn Header="CPU" Binding="{Binding Version}" SortMemberPath="SortKey" Width="70"/>
                    <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="120"/>
                  </DataGrid.Columns>
                </DataGrid>
              </DockPanel>
            </TabItem>
          </TabControl>
        </TabItem>

        <!-- ======================= UNG DUNG ======================= -->
        <TabItem Name="PageApps">
          <TabControl Name="SubApps" Style="{StaticResource SubTabs}">
            <TabItem Name="TabInstall" Header="Thư viện phần mềm" Tag="&#xE71D;">
              <DockPanel>
                <DockPanel DockPanel.Dock="Top" Margin="0,0,0,4">
                  <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Top">
                    <Border Background="#161A20" BorderBrush="#343B47" BorderThickness="1" CornerRadius="6" Margin="0,0,8,0">
                      <StackPanel Orientation="Horizontal">
                        <TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE721;" Foreground="#6B7280" Margin="10,0,0,0" VerticalAlignment="Center"/>
                        <TextBox Name="InstSearch" Width="210" BorderThickness="0" Background="Transparent" ToolTip="Tìm phần mềm"/>
                      </StackPanel>
                    </Border>
                    <Button Name="InstRefreshBtn" Margin="0"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE72C;" Margin="0,1,8,0"/><TextBlock Text="Làm mới"/></StackPanel></Button>
                  </StackPanel>
                  <WrapPanel Name="InstCats"/>
                </DockPanel>
                <Border DockPanel.Dock="Bottom" Style="{StaticResource Panel}" Padding="14,10" Margin="0,12,0,0">
                  <DockPanel>
                    <Button Name="InstRunBtn" DockPanel.Dock="Right" Style="{StaticResource Primary}" Margin="0" Padding="22,8" Content="Cài đặt (0)"/>
                    <Button Name="InstNoneBtn" DockPanel.Dock="Right" Content="Bỏ chọn tất cả" Margin="0,0,10,0"/>
                    <TextBlock Name="InstSelInfo" DockPanel.Dock="Right" VerticalAlignment="Center" Foreground="#2DD4BF" Margin="0,0,14,0"/>
                    <TextBlock Name="InstInfo" Style="{StaticResource Hint}" VerticalAlignment="Center" TextTrimming="CharacterEllipsis" TextWrapping="NoWrap"/>
                  </DockPanel>
                </Border>
                <DataGrid Name="InstGrid" RowHeight="38">
                  <DataGrid.Columns>
                    <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
                    <DataGridTemplateColumn Header="Phần mềm" Width="230" SortMemberPath="Name">
                      <DataGridTemplateColumn.CellTemplate><DataTemplate><TextBlock Text="{Binding Name}" FontWeight="SemiBold" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/></DataTemplate></DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTemplateColumn Header="Mô tả" Width="*">
                      <DataGridTemplateColumn.CellTemplate><DataTemplate><TextBlock Text="{Binding Description}" Foreground="#9CA3AF" VerticalAlignment="Center" TextTrimming="CharacterEllipsis" ToolTip="{Binding Description}"/></DataTemplate></DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTextColumn Header="Nhóm" Binding="{Binding Group}" Width="160"/>
                    <DataGridTemplateColumn Header="Trạng thái" Width="170" SortMemberPath="Status">
                      <DataGridTemplateColumn.CellTemplate>
                        <DataTemplate>
                          <Border CornerRadius="10" Padding="10,3" HorizontalAlignment="Left" VerticalAlignment="Center">
                            <Border.Style><Style TargetType="Border"><Setter Property="Background" Value="Transparent"/><Style.Triggers>
                              <DataTrigger Binding="{Binding Status}" Value="Đã cài"><Setter Property="Background" Value="#134E4A"/></DataTrigger>
                            </Style.Triggers></Style></Border.Style>
                            <TextBlock Text="{Binding Status}" FontSize="12" TextTrimming="CharacterEllipsis" ToolTip="{Binding Status}">
                              <TextBlock.Style><Style TargetType="TextBlock"><Setter Property="Foreground" Value="#8B95A3"/><Style.Triggers>
                                <DataTrigger Binding="{Binding Status}" Value="Đã cài"><Setter Property="Foreground" Value="#5EEAD4"/><Setter Property="FontWeight" Value="SemiBold"/></DataTrigger>
                              </Style.Triggers></Style></TextBlock.Style>
                            </TextBlock>
                          </Border>
                        </DataTemplate>
                      </DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTemplateColumn Header="" Width="96">
                      <DataGridTemplateColumn.CellTemplate>
                        <DataTemplate>
                          <Button Tag="{Binding}" Padding="12,3" Margin="0" FontSize="12" HorizontalAlignment="Left" ToolTip="Cài riêng phần mềm này">
                            <Button.Style><Style TargetType="Button" BasedOn="{StaticResource {x:Type Button}}"><Setter Property="Content" Value="Cài"/><Style.Triggers>
                              <DataTrigger Binding="{Binding Status}" Value="Đã cài"><Setter Property="Content" Value="Cài lại"/></DataTrigger>
                              <DataTrigger Binding="{Binding Status}" Value="Đang cài…"><Setter Property="IsEnabled" Value="False"/></DataTrigger>
                            </Style.Triggers></Style></Button.Style>
                          </Button>
                        </DataTemplate>
                      </DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                  </DataGrid.Columns>
                </DataGrid>
              </DockPanel>
            </TabItem>

            <TabItem Name="TabPrereq" Header="Thành phần Windows" Tag="&#xE74C;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,6">
                  <Button Name="PrqMissingBtn" Content="Chọn mục còn thiếu"/>
                  <Button Name="PrqInstallBtn" Content="Cài mục đã chọn" Style="{StaticResource Primary}"/>
                  <Button Name="PrqRefreshBtn" Content="Kiểm tra lại"/>
                </WrapPanel>
                <TextBlock DockPanel.Dock="Top" Name="PrqSummary" Style="{StaticResource Summary}" Margin="2,0,0,10"/>
                <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,8,0,0" TextWrapping="Wrap" Text="Thư viện bổ trợ nhiều phần mềm cần mới chạy được (lỗi thiếu file .dll, phần mềm không mở). LAWindows tải trực tiếp từ Microsoft, chỉ cài file có chữ ký số hợp lệ của Microsoft, chạy được cả trên Windows 10 cũ không cập nhật."/>
                <DataGrid Name="PrqGrid">
                  <DataGrid.Columns>
                    <DataGridTemplateColumn Header="" Width="36" CellTemplate="{StaticResource CheckCell}"/>
                    <DataGridTextColumn Header="Thành phần" Binding="{Binding Name}" Width="230"/>
                    <DataGridTextColumn Header="Nhóm" Binding="{Binding Group}" Width="100"/>
                    <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="130"/>
                    <DataGridTextColumn Header="Phiên bản" Binding="{Binding Version}" Width="120"/>
                    <DataGridTemplateColumn Header="Dùng cho" Width="*">
                      <DataGridTemplateColumn.CellTemplate><DataTemplate><TextBlock Text="{Binding Description}" Foreground="#9CA3AF" VerticalAlignment="Center" TextTrimming="CharacterEllipsis" ToolTip="{Binding Description}"/></DataTemplate></DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                  </DataGrid.Columns>
                </DataGrid>
              </DockPanel>
            </TabItem>

            <TabItem Name="TabUpdates" Header="Cập nhật phần mềm" Tag="&#xE895;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                  <Button Name="UpdRunBtn" Content="Cập nhật mục đã chọn" Style="{StaticResource Primary}"/>
                  <Button Name="UpdAllBtn" Content="Chọn tất cả"/>
                  <Button Name="UpdNoneBtn" Content="Bỏ chọn"/>
                  <Button Name="UpdRefreshBtn" Content="Kiểm tra lại"/>
                  <TextBlock Name="UpdInfo" Style="{StaticResource Summary}"/>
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

            <TabItem Name="TabApps" Header="Gỡ ứng dụng" Tag="&#xE74D;">
              <DockPanel>
                <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                  <TextBlock Text="Tìm:" VerticalAlignment="Center" Margin="0,0,8,0"/>
                  <TextBox Name="AppSearch" Width="260" Margin="0,0,14,0"/>
                  <CheckBox Name="ShowStore" Content="Hiện ứng dụng Store" IsChecked="True"/>
                  <CheckBox Name="ShowSystem" Content="Hiện thành phần hệ thống"/>
                  <Button Name="AppRefreshBtn" Content="Làm mới"/>
                  <TextBlock Name="AppCount" VerticalAlignment="Center" Foreground="#8B95A3" HorizontalAlignment="Right"/>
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
                <Border DockPanel.Dock="Bottom" Style="{StaticResource Panel}" Padding="12,8" Margin="0,10,0,0">
                  <TextBlock Text="{Binding SelectedItem.Path, ElementName=AppGrid}" Style="{StaticResource Hint}" MinHeight="18"/>
                </Border>
                <DataGrid Name="AppGrid">
                  <DataGrid.Columns>
                    <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
                    <DataGridTextColumn Header="Tên ứng dụng" Binding="{Binding Name}" Width="2*"/>
                    <DataGridTextColumn Header="Nhà phát hành" Binding="{Binding Publisher}" Width="*"/>
                    <DataGridTextColumn Header="Phiên bản" Binding="{Binding Version}" Width="110"/>
                    <DataGridTextColumn Header="Dung lượng" Binding="{Binding SizeText}" SortMemberPath="Size" Width="95"/>
                    <DataGridTextColumn Header="Ngày cài" Binding="{Binding Extra}" SortMemberPath="SortKey" Width="90"/>
                    <DataGridTextColumn Header="Loại" Binding="{Binding Kind}" Width="105"/>
                    <DataGridTextColumn Header="Ghi chú" Binding="{Binding Status}" Width="190"/>
                  </DataGrid.Columns>
                </DataGrid>
              </DockPanel>
            </TabItem>
          </TabControl>
        </TabItem>

        <!-- ======================= SUA LOI ======================= -->
        <TabItem Name="PageFix">
          <TabControl Name="SubFix" Style="{StaticResource SubTabs}">
            <TabItem Name="TabFix" Header="Hệ thống" Tag="&#xE770;">
              <DockPanel>
                <TextBlock DockPanel.Dock="Top" Style="{StaticResource Hint}" Margin="0,0,0,12" Text="Mỗi thẻ sửa một lỗi hay gặp bằng công cụ có sẵn của Windows. Kết quả từng bước được ghi ở trang Nhật ký."/>
                <ScrollViewer VerticalScrollBarVisibility="Auto"><WrapPanel Name="FixPanel"/></ScrollViewer>
              </DockPanel>
            </TabItem>

            <TabItem Name="TabDevices" Header="Thiết bị &amp; driver" Tag="&#xE772;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                  <Button Name="DevScanBtn" Content="Kiểm tra lại" Style="{StaticResource Primary}"/>
                  <Button Name="DevUpdateBtn" Content="Cập nhật driver qua Windows" ToolTip="Mở trang bản cập nhật tùy chọn của Windows Update, nơi Microsoft đưa driver của hãng"/>
                  <Button Name="DevMakerBtn" Content="Trang driver của hãng" ToolTip="Mở trang tải driver của hãng máy; số serial được chép sẵn"/>
                  <Button Name="DevRescanBtn" Content="Dò lại phần cứng" ToolTip="Cho Windows tìm lại thiết bị và gắn driver có sẵn trong máy"/>
                  <Button Name="DevMgrBtn" Content="Mở Device Manager"/>
                </WrapPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                  <TextBlock Text="Thiết bị đang chọn:" Style="{StaticResource Hint}" VerticalAlignment="Center" Margin="0,0,10,0"/>
                  <Button Name="DevCatalogBtn" Content="Tìm trong kho driver Microsoft"/>
                  <Button Name="DevCopyBtn" Content="Chép mã phần cứng"/>
                  <Button Name="DevEnableBtn" Content="Bật thiết bị"/>
                  <TextBlock Name="DevSummary" Style="{StaticResource Summary}"/>
                </WrapPanel>
                <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,10,0,0"
                           Text="Vừa cài lại Windows mà chưa có mạng: tải driver card mạng bằng máy khác, chép qua USB rồi cài. Đã sao lưu driver từ trước thì khôi phục ở trang Sao lưu &amp; khôi phục."/>
                <DataGrid Name="DevGrid" SelectionMode="Single" RowHeight="NaN" MinRowHeight="36">
                  <DataGrid.Columns>
                    <DataGridTextColumn Header="Thiết bị" Binding="{Binding Name, Mode=OneWay}" Width="2*"/>
                    <DataGridTextColumn Header="Loại" Binding="{Binding Group}" Width="130"/>
                    <DataGridTextColumn Header="Tình trạng" Binding="{Binding Status}" Width="210"/>
                    <DataGridTextColumn Header="Cách xử lý" Binding="{Binding Description}" Width="3*">
                      <DataGridTextColumn.ElementStyle><Style TargetType="TextBlock"><Setter Property="TextWrapping" Value="Wrap"/><Setter Property="Margin" Value="8,6"/><Setter Property="VerticalAlignment" Value="Center"/></Style></DataGridTextColumn.ElementStyle>
                    </DataGridTextColumn>
                  </DataGrid.Columns>
                </DataGrid>
              </DockPanel>
            </TabItem>

            <TabItem Name="TabNet" Header="Mạng" Tag="&#xE968;">
              <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel Margin="0,0,6,6">
                  <Grid>
                    <Grid.ColumnDefinitions><ColumnDefinition Width="3*"/><ColumnDefinition Width="2*"/></Grid.ColumnDefinitions>
                    <Border Style="{StaticResource Panel}" Margin="0,0,12,0">
                      <StackPanel>
                        <DockPanel Margin="0,0,0,12">
                          <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                            <Button Name="NetTestBtn" Content="Kiểm tra Internet" Style="{StaticResource Accent}"/>
                            <Button Name="NetRefreshBtn" Content="Làm mới" Margin="0"/>
                          </StackPanel>
                          <StackPanel Orientation="Horizontal"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE968;"/><TextBlock Text="Trạng thái mạng" Style="{StaticResource H2}"/></StackPanel>
                        </DockPanel>
                        <TextBlock Name="NetStatusText" TextWrapping="Wrap" Foreground="#C4CAD3" LineHeight="20" Text="Đang đọc…"/>
                        <TextBlock Name="NetTestInfo" TextWrapping="Wrap" Foreground="#E5E7EB" LineHeight="20" Margin="0,10,0,0"/>
                      </StackPanel>
                    </Border>
                    <Border Grid.Column="1" Style="{StaticResource Panel}">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,12"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE774;"/><TextBlock Text="Đổi DNS" Style="{StaticResource H2}"/></StackPanel>
                        <TextBlock Style="{StaticResource Hint}" Text="DNS nhà mạng chậm hoặc bị chặn web: đổi sang Google / Cloudflare. Chỉ đổi trên card mạng đang kết nối (không đụng VPN)." Margin="0,0,0,10"/>
                        <ComboBox Name="NetDnsCombo" Margin="0,0,0,10"/>
                        <WrapPanel>
                          <Button Name="NetDnsBtn" Content="Áp dụng DNS" Style="{StaticResource Primary}"/>
                          <TextBlock Name="NetDnsInfo" Style="{StaticResource Hint}" VerticalAlignment="Center"/>
                        </WrapPanel>
                      </StackPanel>
                    </Border>
                  </Grid>
                  <WrapPanel Name="NetFixPanel" Margin="0,12,0,0"/>
                </StackPanel>
              </ScrollViewer>
            </TabItem>

            <TabItem Name="TabPrint" Header="Máy in" Tag="&#xE749;">
              <TabControl Name="PrnSub" Style="{StaticResource PillTabs}">
                <TabItem Header="Quét &amp; sửa tự động">
                  <Grid>
                    <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="290"/></Grid.ColumnDefinitions>
                    <DockPanel>
                      <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                        <TextBlock Text="Máy này là:" VerticalAlignment="Center" Margin="0,0,12,0" Foreground="#9CA3AF"/>
                        <RadioButton Name="PrnRoleHost" Content="Máy cắm máy in (chủ)" GroupName="prnrole" Margin="0,0,16,0"/>
                        <RadioButton Name="PrnRoleClient" Content="Máy in qua mạng (khách)" GroupName="prnrole" Margin="0,0,16,0"/>
                        <TextBlock Name="PrnRoleHint" Style="{StaticResource Hint}" VerticalAlignment="Center"/>
                      </WrapPanel>
                      <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,12">
                        <Button Name="PrnAutoBtn" Style="{StaticResource Accent}"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE90F;" Margin="0,1,8,0"/><TextBlock Text="Quét &amp; Sửa"/></StackPanel></Button>
                        <Button Name="PrnCheckBtn" Content="Chỉ kiểm tra"/>
                        <Button Name="PrnFixBtn" Content="Sửa mục đã chọn"/>
                        <Button Name="PrnUndoBtn" Content="Hoàn tác mục đã chọn"/>
                        <TextBlock Name="PrnSummary" Style="{StaticResource Summary}"/>
                      </WrapPanel>
                      <UniformGrid DockPanel.Dock="Top" Columns="4" Margin="0,0,-10,12">
                        <Border Style="{StaticResource Stat}"><StackPanel><TextBlock Name="PrnCntFixed" Text="0" FontSize="20" HorizontalAlignment="Center" Foreground="#38BDF8"/><TextBlock Text="Đã sửa" HorizontalAlignment="Center" Foreground="#8B95A3" FontSize="12"/></StackPanel></Border>
                        <Border Style="{StaticResource Stat}"><StackPanel><TextBlock Name="PrnCntOk" Text="0" FontSize="20" HorizontalAlignment="Center" Foreground="#4ADE80"/><TextBlock Text="Bình thường" HorizontalAlignment="Center" Foreground="#8B95A3" FontSize="12"/></StackPanel></Border>
                        <Border Style="{StaticResource Stat}"><StackPanel><TextBlock Name="PrnCntWarn" Text="0" FontSize="20" HorizontalAlignment="Center" Foreground="#FBBF24"/><TextBlock Text="Chỉ sửa khi gặp lỗi" HorizontalAlignment="Center" Foreground="#8B95A3" FontSize="12"/></StackPanel></Border>
                        <Border Style="{StaticResource Stat}"><StackPanel><TextBlock Name="PrnCntErr" Text="0" FontSize="20" HorizontalAlignment="Center" Foreground="#F87171"/><TextBlock Text="Cần sửa" HorizontalAlignment="Center" Foreground="#8B95A3" FontSize="12"/></StackPanel></Border>
                      </UniformGrid>
                      <TextBlock DockPanel.Dock="Bottom" Text="{Binding SelectedItem.Description, ElementName=PrnGrid}" Style="{StaticResource Hint}" MinHeight="34" Margin="0,8,0,0"/>
                      <DataGrid Name="PrnGrid" MinHeight="160">
                        <DataGrid.Columns>
                          <DataGridTemplateColumn Header="" Width="36" CellTemplate="{StaticResource CheckCell}"/>
                          <DataGridTextColumn Header="Mục kiểm tra" Binding="{Binding Name}" Width="2*"/>
                          <DataGridTextColumn Header="Làm trên" Binding="{Binding Group}" Width="105"/>
                          <DataGridTextColumn Header="Sửa mã lỗi" Binding="{Binding Extra}" Width="95"/>
                          <DataGridTextColumn Header="Hiện trạng" Binding="{Binding Path}" Width="1.5*"/>
                          <DataGridTextColumn Header="Đánh giá" Binding="{Binding Status}" Width="125"/>
                        </DataGrid.Columns>
                      </DataGrid>
                    </DockPanel>
                    <Border Grid.Column="1" Style="{StaticResource Panel}" Margin="14,0,0,0" Padding="14,12">
                      <DockPanel>
                        <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                          <Button Name="PrnLogClearBtn" DockPanel.Dock="Right" Style="{StaticResource IconBtn}" Content="&#xE74D;" ToolTip="Xóa nhật ký"/>
                          <TextBlock Text="Nhật ký" Foreground="#9CA3AF"/>
                        </DockPanel>
                        <TextBox Name="PrnLog" IsReadOnly="True" Background="Transparent" BorderThickness="0" Padding="0" FontFamily="Consolas" FontSize="11.5" Foreground="#C4CAD3"
                                 TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" VerticalContentAlignment="Top"/>
                      </DockPanel>
                    </Border>
                  </Grid>
                </TabItem>
                <TabItem Header="Theo mã lỗi máy in">
                  <StackPanel>
                    <Border Style="{StaticResource Panel}">
                      <StackPanel>
                        <TextBlock Text="Mã lỗi Windows báo khi in / thêm máy in" Style="{StaticResource H2}" HorizontalAlignment="Left"/>
                        <WrapPanel Margin="0,12,0,8">
                          <ComboBox Name="PrnErrCombo" Width="460" IsEditable="True" Margin="0,0,8,4"/>
                          <Button Name="PrnErrBtn" Content="Chọn cách sửa" Style="{StaticResource Primary}"/>
                          <Button Name="PrnErrFixBtn" Content="Sửa ngay các mục đã chọn"/>
                        </WrapPanel>
                        <TextBlock Name="PrnErrInfo" Style="{StaticResource Hint}" LineHeight="20" Text="Chọn hoặc gõ mã lỗi Windows báo (vd 0x0000011b), LAWindows chọn sẵn cách sửa ở bảng Quét &amp; sửa tự động."/>
                      </StackPanel>
                    </Border>
                    <TextBlock Style="{StaticResource Hint}" Margin="2,12,0,0" Text="Hỗ trợ: 0x0000011b, 0x00000709, 0x00000bc4, 0x00000bcb, 0x0000007c, 0x000003e3, 0x00000040, 0x00000002, 0x00000057, 0x00000006, 0x80070035, 0x80004005, 3227320323. Mục nào hạ bảo mật đều có cảnh báo ⚠, không được chọn sẵn và hoàn tác được."/>
                  </StackPanel>
                </TabItem>
                <TabItem Header="Tiện ích">
                  <ScrollViewer VerticalScrollBarVisibility="Auto">
                    <StackPanel Margin="0,0,6,6">
                      <Border Style="{StaticResource Panel}">
                        <StackPanel>
                          <StackPanel Orientation="Horizontal" Margin="0,0,0,12"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE90F;"/><TextBlock Text="Spooler &amp; dịch vụ" Style="{StaticResource H2}"/></StackPanel>
                          <UniformGrid Columns="3">
                            <Button Name="PrnClearQueueBtn" Style="{StaticResource Tool}" Content="Xóa hàng đợi in (lệnh in bị kẹt)"/>
                            <Button Name="PrnSpoolerBtn" Style="{StaticResource Tool}" Content="Chạy lại Print Spooler"/>
                            <Button Name="PrnSpoolPermBtn" Style="{StaticResource Tool}" Content="Khôi phục quyền thư mục Spooler"/>
                            <Button Name="PrnMgmtBtn" Style="{StaticResource Tool}" Content="Mở Print Management"/>
                            <Button Name="PrnSrvPropBtn" Style="{StaticResource Tool}" Content="Mở Print Server Properties (driver)"/>
                            <Button Name="PrnPrintersBtn" Style="{StaticResource Tool}" Content="Mở Thiết bị &amp; Máy in"/>
                          </UniformGrid>
                        </StackPanel>
                      </Border>
                      <Border Style="{StaticResource Panel}" Margin="0,12,0,0">
                        <StackPanel>
                          <StackPanel Orientation="Horizontal" Margin="0,0,0,12"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE8D7;"/><TextBlock Text="Credential &amp; chia sẻ" Style="{StaticResource H2}"/></StackPanel>
                          <UniformGrid Columns="3">
                            <Button Name="PrnCredMgrBtn" Style="{StaticResource Tool}" Content="Quản lý Credential"/>
                            <Button Name="PrnCredAddBtn" Style="{StaticResource Tool}" Content="Thêm thông tin đăng nhập máy chủ…"/>
                            <Button Name="PrnAdvShareBtn" Style="{StaticResource Tool}" Content="Cài đặt chia sẻ nâng cao"/>
                            <Button Name="PrnShareAllBtn" Style="{StaticResource Tool}" Content="Chia sẻ tất cả máy in của máy này"/>
                          </UniformGrid>
                          <TextBlock Style="{StaticResource Hint}" FontSize="12" Margin="0,4,0,0" Text="Máy khách hỏi mật khẩu hoặc báo 'Access is denied' khi vào máy chủ: lưu tài khoản của máy chủ bằng 'Thêm thông tin đăng nhập'. Bật/tắt 'Password protected sharing' trong Cài đặt chia sẻ nâng cao."/>
                        </StackPanel>
                      </Border>
                      <Border Style="{StaticResource Panel}" Margin="0,12,0,0">
                        <StackPanel>
                          <StackPanel Orientation="Horizontal" Margin="0,0,0,10"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE968;"/><TextBlock Text="Kết nối máy in chia sẻ (làm trên máy khách)" Style="{StaticResource H2}"/></StackPanel>
                          <WrapPanel>
                            <TextBlock Text="Tên máy hoặc IP máy cắm máy in:" VerticalAlignment="Center" Margin="0,0,8,6"/>
                            <TextBox Name="PrnServer" Width="180" Margin="0,0,8,6"/>
                            <Button Name="PrnTestBtn" Content="Kiểm tra máy chủ" Margin="0,0,8,6"/>
                            <ComboBox Name="PrnShareCombo" Width="240" Margin="0,0,8,6"/>
                            <Button Name="PrnAddBtn" Content="Thêm máy in" Style="{StaticResource Primary}" Margin="0,0,8,6"/>
                          </WrapPanel>
                          <TextBlock Name="PrnTestInfo" Style="{StaticResource Hint}"/>
                        </StackPanel>
                      </Border>
                      <Border Style="{StaticResource Panel}" Margin="0,12,0,0">
                        <StackPanel>
                          <StackPanel Orientation="Horizontal" Margin="0,0,0,10"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE749;"/><TextBlock Text="Cài đặt máy in nhanh" Style="{StaticResource H2}"/></StackPanel>
                          <TextBlock Text="Thêm qua Local Port (\\Máy-chủ\Tên-máy-in):" Margin="0,0,0,6"/>
                          <WrapPanel>
                            <TextBox Name="PrnLocalPort" Width="330" Margin="0,0,8,6" ToolTip="Ví dụ \\KETOAN-PC\Canon2900 hoặc \\192.168.1.10\Canon"/>
                            <Button Name="PrnLocalPortBtn" Content="Tạo cổng + mở wizard" Margin="0,0,8,6"/>
                          </WrapPanel>
                          <TextBlock Style="{StaticResource Hint}" FontSize="12" Text="LAWindows tạo sẵn cổng Local Port rồi mở Add Printer Wizard – chọn 'Add a local printer', chọn cổng vừa tạo và driver máy in. In qua Local Port né được lỗi RPC 0x0000011b / 0x00000709."/>
                          <TextBlock Text="Thêm qua TCP/IP (máy in mạng có địa chỉ IP riêng):" Margin="0,14,0,6"/>
                          <Button Name="PrnWizardBtn" Content="Mở Add Printer Wizard" HorizontalAlignment="Left"/>
                          <TextBlock Style="{StaticResource Hint}" FontSize="12" Margin="0,6,0,0" Text="Trong wizard chọn 'Add a printer using an IP address or hostname' rồi nhập IP của máy in."/>
                        </StackPanel>
                      </Border>
                    </StackPanel>
                  </ScrollViewer>
                </TabItem>
              </TabControl>
            </TabItem>
          </TabControl>
        </TabItem>

        <!-- ======================= BAO TRI & SAO LUU ======================= -->
        <TabItem Name="PageMaint">
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <WrapPanel Name="BackupPanel">
              <Border Style="{StaticResource Card}">
                <StackPanel>
                  <TextBlock Text="Cấu hình LAWindows" FontWeight="SemiBold" FontSize="14" Foreground="#F3F4F6"/>
                  <TextBlock Style="{StaticResource Hint}" Margin="0,6,0,12" Text="Lưu các mục đang tick ở mọi trang (dọn rác, tinh chỉnh, gỡ, cài phần mềm) ra file để dùng lại hoặc áp dụng cho máy khác. Nhập cấu hình chỉ tick sẵn, không tự chạy."/>
                  <WrapPanel>
                    <Button Name="ExportBtn" Content="💾 Xuất cấu hình" Margin="0,0,8,4"/>
                    <Button Name="ImportBtn" Content="📂 Nhập cấu hình" Margin="0,0,8,4"/>
                  </WrapPanel>
                </StackPanel>
              </Border>
            </WrapPanel>
          </ScrollViewer>
        </TabItem>

        <!-- ======================= THIET LAP ======================= -->
        <TabItem Name="PageSetup">
          <TabControl Name="SubSetup" Style="{StaticResource SubTabs}">
            <TabItem Name="TabIdent" Header="Định danh" Tag="&#xE779;">
              <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel MaxWidth="760" HorizontalAlignment="Left" Margin="0,0,6,6">
                  <Border Style="{StaticResource Panel}">
                    <StackPanel>
                      <StackPanel Orientation="Horizontal" Margin="0,0,0,6"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE7F8;"/><TextBlock Text="Tên và nhóm làm việc của máy" Style="{StaticResource H2}"/></StackPanel>
                      <TextBlock Style="{StaticResource Hint}" Margin="0,0,0,14" Text="Tên máy hiện trong mạng nội bộ (chia sẻ máy in, thư mục). Đổi tên máy hoặc Workgroup cần khởi động lại máy."/>
                      <Grid>
                        <Grid.ColumnDefinitions><ColumnDefinition Width="150"/><ColumnDefinition/></Grid.ColumnDefinitions>
                        <Grid.RowDefinitions><RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/></Grid.RowDefinitions>
                        <TextBlock Style="{StaticResource Lbl}" Text="Tên máy" VerticalAlignment="Center"/>
                        <TextBox Grid.Column="1" Name="IdName" Margin="0,0,0,10" MaxLength="15" ToolTip="Tối đa 15 ký tự: chữ không dấu, số, dấu gạch ngang"/>
                        <TextBlock Grid.Row="1" Style="{StaticResource Lbl}" Text="Mô tả" VerticalAlignment="Center"/>
                        <TextBox Grid.Row="1" Grid.Column="1" Name="IdDesc" Margin="0,0,0,10" ToolTip="Ví dụ: Máy kế toán tầng 2"/>
                        <TextBlock Grid.Row="2" Style="{StaticResource Lbl}" Text="Workgroup" VerticalAlignment="Center"/>
                        <TextBox Grid.Row="2" Grid.Column="1" Name="IdWg" Margin="0,0,0,10" MaxLength="15" ToolTip="Các máy chia sẻ máy in / thư mục cho nhau nên cùng Workgroup (mặc định WORKGROUP)"/>
                        <TextBlock Grid.Row="3" Style="{StaticResource Lbl}" Text="Chủ sở hữu" VerticalAlignment="Center"/>
                        <TextBox Grid.Row="3" Grid.Column="1" Name="IdOwner" Margin="0,0,0,10"/>
                        <TextBlock Grid.Row="4" Style="{StaticResource Lbl}" Text="Tổ chức" VerticalAlignment="Center"/>
                        <TextBox Grid.Row="4" Grid.Column="1" Name="IdOrg" Margin="0,0,0,10"/>
                      </Grid>
                      <TextBlock Name="IdInfo" Style="{StaticResource Hint}" Margin="0,2,0,12"/>
                      <WrapPanel>
                        <Button Name="IdSaveBtn" Content="Lưu thay đổi" Style="{StaticResource Primary}"/>
                        <Button Name="IdReloadBtn" Content="Tải lại"/>
                        <Button Name="IdSysBtn" Content="Mở System Properties"/>
                      </WrapPanel>
                    </StackPanel>
                  </Border>
                </StackPanel>
              </ScrollViewer>
            </TabItem>

            <TabItem Name="TabAccounts" Header="Tài khoản" Tag="&#xE716;">
              <DockPanel>
                <WrapPanel DockPanel.Dock="Top" Margin="0,0,0,6">
                  <Button Name="AccAddBtn" Content="+ Thêm tài khoản" Style="{StaticResource Primary}"/>
                  <Button Name="AccAdminBtn" Content="Cấp / bỏ quyền Admin"/>
                  <Button Name="AccToggleBtn" Content="Khóa / mở khóa"/>
                  <Button Name="AccPwdBtn" Content="Đặt mật khẩu…"/>
                  <Button Name="AccDelBtn" Content="Xóa tài khoản" Style="{StaticResource Danger}"/>
                  <Button Name="AccRefreshBtn" Content="Làm mới"/>
                  <Button Name="AccNetplwizBtn" Content="Mở netplwiz"/>
                </WrapPanel>
                <TextBlock DockPanel.Dock="Top" Name="AccSummary" Style="{StaticResource Summary}" Margin="2,0,0,10"/>
                <TextBlock DockPanel.Dock="Bottom" Style="{StaticResource Hint}" Margin="0,8,0,0" Text="Chọn một tài khoản rồi bấm nút ở trên. Xóa tài khoản giữ lại thư mục C:\Users\tên-tài-khoản. Tài khoản Microsoft (email) quản lý trong Cài đặt › Tài khoản."/>
                <DataGrid Name="AccGrid" SelectionMode="Single">
                  <DataGrid.Columns>
                    <DataGridTextColumn Header="Tài khoản" Binding="{Binding Name}" Width="1.3*"/>
                    <DataGridTextColumn Header="Quyền" Binding="{Binding Group}" Width="120"/>
                    <DataGridTextColumn Header="Trạng thái" Binding="{Binding Status}" Width="110"/>
                    <DataGridTextColumn Header="Mật khẩu" Binding="{Binding Kind}" Width="90"/>
                    <DataGridTextColumn Header="Đăng nhập gần nhất" Binding="{Binding Version}" SortMemberPath="SortKey" Width="150"/>
                    <DataGridTextColumn Header="Ghi chú" Binding="{Binding Extra}" Width="1.6*"/>
                  </DataGrid.Columns>
                </DataGrid>
              </DockPanel>
            </TabItem>

            <TabItem Name="TabPersonal" Header="Cá nhân hóa" Tag="&#xE790;">
              <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel Margin="0,0,6,6">
                  <WrapPanel>
                    <Border Style="{StaticResource Panel}" Width="330" Margin="0,0,12,12">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,12"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE790;"/><TextBlock Text="Chế độ màu của Windows" Style="{StaticResource H2}"/></StackPanel>
                        <TextBlock Text="Thanh tác vụ, Start" Margin="0,0,0,5"/>
                        <ComboBox Name="PsWinMode" Margin="0,0,0,10"><ComboBoxItem Content="Sáng"/><ComboBoxItem Content="Tối"/></ComboBox>
                        <TextBlock Text="Ứng dụng" Margin="0,0,0,5"/>
                        <ComboBox Name="PsAppMode" Margin="0,0,0,10"><ComboBoxItem Content="Sáng"/><ComboBoxItem Content="Tối"/></ComboBox>
                      </StackPanel>
                    </Border>
                    <Border Style="{StaticResource Panel}" Width="330" Margin="0,0,12,12">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,12"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE8FC;"/><TextBlock Text="Biểu tượng trên màn hình" Style="{StaticResource H2}"/></StackPanel>
                        <CheckBox Name="PsIconThisPC" Content="This PC (Máy tính)" Margin="0,0,0,6"/>
                        <CheckBox Name="PsIconUserFiles" Content="Thư mục người dùng" Margin="0,0,0,6"/>
                        <CheckBox Name="PsIconNetwork" Content="Network (Mạng)" Margin="0,0,0,6"/>
                        <CheckBox Name="PsIconRecycle" Content="Thùng rác" Margin="0,0,0,6"/>
                        <CheckBox Name="PsIconControl" Content="Control Panel" Margin="0,0,0,6"/>
                      </StackPanel>
                    </Border>
                  </WrapPanel>
                  <WrapPanel>
                    <Button Name="PsApplyBtn" Content="Áp dụng" Style="{StaticResource Primary}"/>
                    <Button Name="PsReloadBtn" Content="Tải lại"/>
                    <Button Name="PsSettingsBtn" Content="Mở Cài đặt Cá nhân hóa"/>
                    <Button Name="PsTweaksBtn" Content="Đuôi file, file ẩn, hiệu ứng trong suốt…"/>
                  </WrapPanel>
                  <TextBlock Style="{StaticResource Hint}" Margin="2,6,0,0" Text="Đổi biểu tượng màn hình sẽ khởi động lại File Explorer (các cửa sổ thư mục đang mở sẽ đóng)."/>
                </StackPanel>
              </ScrollViewer>
            </TabItem>

            <TabItem Name="TabPower" Header="Pin &amp; Nguồn" Tag="&#xE83F;">
              <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel Margin="0,0,6,6">
                  <WrapPanel>
                    <Border Style="{StaticResource Panel}" Width="330" Margin="0,0,12,12">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,12"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE83F;"/><TextBlock Text="Pin" Style="{StaticResource H2}"/></StackPanel>
                        <TextBlock Name="BatTitle" FontSize="22" FontWeight="SemiBold" Text="–"/>
                        <ProgressBar Name="BatBar" Height="8" Maximum="100" Margin="0,8,0,8"/>
                        <TextBlock Name="BatInfo" Style="{StaticResource Hint}" Margin="0,0,0,12"/>
                        <Button Name="BatReportBtn" Content="Báo cáo pin chi tiết" HorizontalAlignment="Left"/>
                      </StackPanel>
                    </Border>
                    <Border Style="{StaticResource Panel}" Width="330" Margin="0,0,12,12">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,12"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE945;"/><TextBlock Text="Chế độ nguồn" Style="{StaticResource H2}"/></StackPanel>
                        <TextBlock Name="PwrInfo" Style="{StaticResource Hint}" Margin="0,0,0,10"/>
                        <ComboBox Name="PwrCombo" Margin="0,0,0,10"/>
                        <WrapPanel>
                          <Button Name="PwrApplyBtn" Content="Áp dụng" Style="{StaticResource Primary}"/>
                          <Button Name="PwrUltBtn" Content="+ Hiệu suất tối đa"/>
                        </WrapPanel>
                      </StackPanel>
                    </Border>
                    <Border Style="{StaticResource Panel}" Width="330" Margin="0,0,12,12">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,12"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE7E8;"/><TextBlock Text="Khởi động &amp; ngủ đông" Style="{StaticResource H2}"/></StackPanel>
                        <CheckBox Name="PwFast" Content="Fast Startup (khởi động nhanh)" Margin="0,0,0,4"/>
                        <TextBlock Style="{StaticResource Hint}" Margin="26,0,0,10" Text="Bật máy nhanh hơn nhưng Tắt máy không làm mới Windows như Restart. Tắt đi nếu máy hay lỗi sau khi bật, cập nhật treo hoặc dùng song song 2 hệ điều hành."/>
                        <CheckBox Name="PwHib" Content="Ngủ đông (Hibernate)" Margin="0,0,0,4"/>
                        <TextBlock Name="PwHibInfo" Style="{StaticResource Hint}" Margin="26,0,0,12"/>
                        <Button Name="PwOptApplyBtn" Content="Áp dụng" Style="{StaticResource Primary}" HorizontalAlignment="Left"/>
                      </StackPanel>
                    </Border>
                    <Border Style="{StaticResource Panel}" Width="330" Margin="0,0,12,12">
                      <StackPanel>
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,12"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE708;"/><TextBlock Text="Tắt màn hình &amp; ngủ" Style="{StaticResource H2}"/></StackPanel>
                        <Grid>
                          <Grid.ColumnDefinitions><ColumnDefinition Width="120"/><ColumnDefinition/><ColumnDefinition Name="PwDcCol"/></Grid.ColumnDefinitions>
                          <Grid.RowDefinitions><RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/></Grid.RowDefinitions>
                          <TextBlock Grid.Column="1" Text="Cắm sạc" Style="{StaticResource Lbl}" Margin="0,0,0,6"/>
                          <TextBlock Grid.Column="2" Name="PwDcHead" Text="Dùng pin" Style="{StaticResource Lbl}" Margin="6,0,0,6"/>
                          <TextBlock Grid.Row="1" Text="Tắt màn hình" VerticalAlignment="Center"/>
                          <ComboBox Grid.Row="1" Grid.Column="1" Name="PwMonAc" Margin="0,0,0,8"><ComboBoxItem Content="Không bao giờ" Tag="0"/><ComboBoxItem Content="1 phút" Tag="1"/><ComboBoxItem Content="2 phút" Tag="2"/><ComboBoxItem Content="3 phút" Tag="3"/><ComboBoxItem Content="5 phút" Tag="5"/><ComboBoxItem Content="10 phút" Tag="10"/><ComboBoxItem Content="15 phút" Tag="15"/><ComboBoxItem Content="20 phút" Tag="20"/><ComboBoxItem Content="30 phút" Tag="30"/><ComboBoxItem Content="45 phút" Tag="45"/><ComboBoxItem Content="1 giờ" Tag="60"/><ComboBoxItem Content="2 giờ" Tag="120"/><ComboBoxItem Content="3 giờ" Tag="180"/><ComboBoxItem Content="5 giờ" Tag="300"/></ComboBox>
                          <ComboBox Grid.Row="1" Grid.Column="2" Name="PwMonDc" Margin="6,0,0,8"><ComboBoxItem Content="Không bao giờ" Tag="0"/><ComboBoxItem Content="1 phút" Tag="1"/><ComboBoxItem Content="2 phút" Tag="2"/><ComboBoxItem Content="3 phút" Tag="3"/><ComboBoxItem Content="5 phút" Tag="5"/><ComboBoxItem Content="10 phút" Tag="10"/><ComboBoxItem Content="15 phút" Tag="15"/><ComboBoxItem Content="20 phút" Tag="20"/><ComboBoxItem Content="30 phút" Tag="30"/><ComboBoxItem Content="45 phút" Tag="45"/><ComboBoxItem Content="1 giờ" Tag="60"/><ComboBoxItem Content="2 giờ" Tag="120"/><ComboBoxItem Content="3 giờ" Tag="180"/><ComboBoxItem Content="5 giờ" Tag="300"/></ComboBox>
                          <TextBlock Grid.Row="2" Text="Ngủ (Sleep)" VerticalAlignment="Center"/>
                          <ComboBox Grid.Row="2" Grid.Column="1" Name="PwSleepAc" Margin="0,0,0,8"><ComboBoxItem Content="Không bao giờ" Tag="0"/><ComboBoxItem Content="1 phút" Tag="1"/><ComboBoxItem Content="2 phút" Tag="2"/><ComboBoxItem Content="3 phút" Tag="3"/><ComboBoxItem Content="5 phút" Tag="5"/><ComboBoxItem Content="10 phút" Tag="10"/><ComboBoxItem Content="15 phút" Tag="15"/><ComboBoxItem Content="20 phút" Tag="20"/><ComboBoxItem Content="30 phút" Tag="30"/><ComboBoxItem Content="45 phút" Tag="45"/><ComboBoxItem Content="1 giờ" Tag="60"/><ComboBoxItem Content="2 giờ" Tag="120"/><ComboBoxItem Content="3 giờ" Tag="180"/><ComboBoxItem Content="5 giờ" Tag="300"/></ComboBox>
                          <ComboBox Grid.Row="2" Grid.Column="2" Name="PwSleepDc" Margin="6,0,0,8"><ComboBoxItem Content="Không bao giờ" Tag="0"/><ComboBoxItem Content="1 phút" Tag="1"/><ComboBoxItem Content="2 phút" Tag="2"/><ComboBoxItem Content="3 phút" Tag="3"/><ComboBoxItem Content="5 phút" Tag="5"/><ComboBoxItem Content="10 phút" Tag="10"/><ComboBoxItem Content="15 phút" Tag="15"/><ComboBoxItem Content="20 phút" Tag="20"/><ComboBoxItem Content="30 phút" Tag="30"/><ComboBoxItem Content="45 phút" Tag="45"/><ComboBoxItem Content="1 giờ" Tag="60"/><ComboBoxItem Content="2 giờ" Tag="120"/><ComboBoxItem Content="3 giờ" Tag="180"/><ComboBoxItem Content="5 giờ" Tag="300"/></ComboBox>
                          <TextBlock Grid.Row="3" Name="PwLidLbl" Text="Gập màn hình" VerticalAlignment="Center"/>
                          <ComboBox Grid.Row="3" Grid.Column="1" Name="PwLidAc" Margin="0,0,0,8"><ComboBoxItem Content="Không làm gì" Tag="0"/><ComboBoxItem Content="Ngủ (Sleep)" Tag="1"/><ComboBoxItem Content="Ngủ đông" Tag="2"/><ComboBoxItem Content="Tắt máy" Tag="3"/></ComboBox>
                          <ComboBox Grid.Row="3" Grid.Column="2" Name="PwLidDc" Margin="6,0,0,8"><ComboBoxItem Content="Không làm gì" Tag="0"/><ComboBoxItem Content="Ngủ (Sleep)" Tag="1"/><ComboBoxItem Content="Ngủ đông" Tag="2"/><ComboBoxItem Content="Tắt máy" Tag="3"/></ComboBox>
                        </Grid>
                        <WrapPanel Margin="0,6,0,0">
                          <Button Name="PwTimeApplyBtn" Content="Áp dụng" Style="{StaticResource Primary}"/>
                        </WrapPanel>
                      </StackPanel>
                    </Border>
                  </WrapPanel>
                </StackPanel>
              </ScrollViewer>
            </TabItem>

            <TabItem Name="TabLicense" Header="Bản quyền" Tag="&#xE8D7;">
              <ScrollViewer VerticalScrollBarVisibility="Auto">
                <StackPanel Margin="0,0,6,6" MaxWidth="1000" HorizontalAlignment="Left">
                  <Border Style="{StaticResource Panel}" Margin="0,0,0,12">
                    <DockPanel>
                      <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Top">
                        <Button Name="LicRefreshBtn" Content="Làm mới"/>
                        <Button Name="LicSettingsBtn" Content="Cài đặt kích hoạt" Margin="0"/>
                      </StackPanel>
                      <TextBlock DockPanel.Dock="Left" Style="{StaticResource CardIcon}" Text="&#xE7C4;" FontSize="22" Margin="0,2,14,0" VerticalAlignment="Top"/>
                      <StackPanel>
                        <TextBlock Name="LicWinName" FontSize="16" FontWeight="SemiBold" Text="Windows"/>
                        <TextBlock Name="LicWinStatus" FontWeight="SemiBold" Margin="0,4,0,2" Text="Đang đọc…"/>
                        <StackPanel Name="LicWinMore" Margin="0,6,0,0"/>
                      </StackPanel>
                    </DockPanel>
                  </Border>

                  <Border Style="{StaticResource Panel}" Margin="0,0,0,12">
                    <StackPanel>
                      <StackPanel Orientation="Horizontal" Margin="0,0,0,10"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE192;"/><TextBlock Text="Kích hoạt Windows bằng key" Style="{StaticResource H2}"/></StackPanel>
                      <DockPanel Margin="0,0,0,12">
                        <Button Name="LicBiosBtn" DockPanel.Dock="Right" Content="Dùng key trong BIOS" Margin="0"/>
                        <StackPanel>
                          <TextBlock Text="Key trong BIOS" FontWeight="SemiBold"/>
                          <TextBlock Name="LicBiosInfo" Style="{StaticResource Hint}"/>
                        </StackPanel>
                      </DockPanel>
                      <TextBlock Text="Key bản quyền" FontWeight="SemiBold"/>
                      <TextBlock Style="{StaticResource Hint}" Margin="0,0,0,8" Text="Key Retail / OEM / MAK mua từ Microsoft hoặc đại lý ủy quyền. Kích hoạt vĩnh viễn, cần kết nối Internet."/>
                      <DockPanel>
                        <Button Name="LicKeyBtn" DockPanel.Dock="Right" Content="Kích hoạt bằng key" Style="{StaticResource Primary}" Margin="8,0,0,0"/>
                        <TextBox Name="LicKey" MaxLength="29" FontFamily="Consolas" ToolTip="XXXXX-XXXXX-XXXXX-XXXXX-XXXXX"/>
                      </DockPanel>
                    </StackPanel>
                  </Border>

                  <Border Style="{StaticResource Panel}" Margin="0,0,0,12">
                    <StackPanel>
                      <StackPanel Orientation="Horizontal" Margin="0,0,0,10"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE8A5;"/><TextBlock Text="Microsoft Office, Visio, Project" Style="{StaticResource H2}"/></StackPanel>
                      <StackPanel Name="LicOfficeList"/>
                      <TextBlock Name="LicOfficeInfo" Style="{StaticResource Hint}" Margin="0,4,0,10"/>
                      <DockPanel Name="LicOfficeKeyRow">
                        <Button Name="LicOfficeActBtn" DockPanel.Dock="Right" Content="Kích hoạt lại" Margin="8,0,0,0"/>
                        <Button Name="LicOfficeKeyBtn" DockPanel.Dock="Right" Content="Nhập key &amp; kích hoạt" Style="{StaticResource Primary}" Margin="8,0,0,0"/>
                        <TextBox Name="LicOfficeKey" MaxLength="29" FontFamily="Consolas" ToolTip="Key Office XXXXX-XXXXX-XXXXX-XXXXX-XXXXX"/>
                      </DockPanel>
                    </StackPanel>
                  </Border>

                  <Border Style="{StaticResource Panel}" Margin="0,0,0,12">
                    <StackPanel>
                      <StackPanel Orientation="Horizontal" Margin="0,0,0,10"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE83D;"/><TextBlock Text="Bảo vệ &amp; phần mềm cần bản quyền riêng" Style="{StaticResource H2}"/></StackPanel>
                      <StackPanel Name="LicAvList" Margin="0,0,0,8"/>
                      <TextBlock Style="{StaticResource Hint}" Margin="0,0,0,8" Text="Phần mềm thương mại đã cài trên máy. Mỗi phần mềm tự quản lý giấy phép – kiểm tra trong mục Help / About / License của phần mềm đó."/>
                      <DataGrid Name="LicAppGrid" MaxHeight="300">
                        <DataGrid.Columns>
                          <DataGridTextColumn Header="Phần mềm" Binding="{Binding Name}" Width="2*"/>
                          <DataGridTextColumn Header="Nhà phát hành" Binding="{Binding Publisher}" Width="1.4*"/>
                          <DataGridTextColumn Header="Phiên bản" Binding="{Binding Version}" Width="110"/>
                          <DataGridTextColumn Header="Ghi chú" Binding="{Binding Extra}" Width="1.6*"/>
                        </DataGrid.Columns>
                      </DataGrid>
                    </StackPanel>
                  </Border>

                  <Border Style="{StaticResource Panel}">
                    <StackPanel>
                      <StackPanel Orientation="Horizontal" Margin="0,0,0,4"><TextBlock Style="{StaticResource CardIcon}" Text="&#xE74D;"/><TextBlock Text="Dọn kích hoạt Windows" Style="{StaticResource H2}"/></StackPanel>
                      <TextBlock Style="{StaticResource Hint}" Margin="0,0,0,10" Text="Dùng trước khi bán / chuyển máy, hoặc khi đổi từ key cũ sang key mới. Có thể chọn nhiều mục."/>
                      <CheckBox Name="LicClrUpk" Content="Gỡ key Windows (slmgr /upk + /cpky) – Windows về chưa kích hoạt" Margin="0,0,0,8"/>
                      <CheckBox Name="LicClrKms" Content="Xóa cấu hình máy chủ KMS (slmgr /ckms)" Margin="0,0,0,8"/>
                      <CheckBox Name="LicClrRearm" Content="Đặt lại thời gian dùng thử (slmgr /rearm) – cần khởi động lại" Margin="0,0,0,10"/>
                      <Button Name="LicCleanBtn" Content="Dọn kích hoạt" Style="{StaticResource Danger}" HorizontalAlignment="Left"/>
                    </StackPanel>
                  </Border>
                </StackPanel>
              </ScrollViewer>
            </TabItem>
          </TabControl>
        </TabItem>

        <!-- ======================= NHAT KY ======================= -->
        <TabItem Name="PageLog">
          <DockPanel>
            <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,10">
              <Button Name="LogOpenBtn" Content="Mở thư mục nhật ký &amp; sao lưu"/>
              <Button Name="LogClearBtn" Content="Xóa màn hình"/>
              <TextBlock Style="{StaticResource Hint}" VerticalAlignment="Center" Margin="8,0,0,0" Text="Khóa registry bị xóa được xuất ra file .reg trong thư mục này; nhấp đúp để khôi phục."/>
            </StackPanel>
            <TextBox Name="LogBox" IsReadOnly="True" FontFamily="Consolas" FontSize="12" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto" TextWrapping="NoWrap"
                     Background="#161A20" Foreground="#C4CAD3" VerticalContentAlignment="Top" Padding="10,8"/>
          </DockPanel>
        </TabItem>

        <!-- ======================= GIOI THIEU ======================= -->
        <TabItem Name="PageAbout">
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <StackPanel MaxWidth="900" HorizontalAlignment="Left" Margin="0,0,12,12">
              <Border Style="{StaticResource Panel}" Padding="20" Margin="0,0,0,12">
                <DockPanel>
                  <Border DockPanel.Dock="Left" Width="100" Height="100" CornerRadius="16" Margin="0,0,20,0" VerticalAlignment="Top">
                    <Image Name="AboutLogo" RenderOptions.BitmapScalingMode="HighQuality"/>
                  </Border>
                  <StackPanel>
                    <TextBlock Text="LAWindows" FontSize="26" FontWeight="Bold" Foreground="#2DD4BF"/>
                    <TextBlock Name="AboutVersion" Foreground="#8B95A3" Margin="0,2,0,8"/>
                    <TextBlock TextWrapping="Wrap" Foreground="#C4CAD3" LineHeight="20">Dọn rác, gỡ ứng dụng sạch, tối ưu và sửa lỗi Windows 10/11 trong một phần mềm nhỏ gọn, giao diện tiếng Việt, chạy tốt cả trên máy cấu hình yếu. Miễn phí, mã nguồn mở và tự cập nhật từ GitHub.</TextBlock>
                    <WrapPanel Margin="0,12,0,0">
                      <Button Name="AboutUpdateBtn" Content="🔄 Kiểm tra bản mới" Style="{StaticResource Primary}"/>
                      <Button Name="AboutGithubBtn" Content="Mã nguồn trên GitHub"/>
                      <Button Name="AboutChangesBtn" Content="Có gì mới"/>
                      <Button Name="AboutUninstBtn" Content="Gỡ LAWindows" ToolTip="Xóa lịch dọn tự động, lối tắt trong Start Menu và bản cài trong C:\Program Files\LAWindows. Thư mục sao lưu (.reg) trong %LOCALAPPDATA%\LAWindows được giữ lại."/>
                    </WrapPanel>
                    <StackPanel Orientation="Horizontal" Margin="0,12,0,0">
                      <TextBlock Text="Chế độ nhẹ:" Width="80" VerticalAlignment="Center" Foreground="#8B95A3" Margin="0,0,10,0"/>
                      <ComboBox Name="AboutLiteCombo" Width="200">
                        <ComboBoxItem Content="Tự động (máy yếu)" Tag="auto"/>
                        <ComboBoxItem Content="Bật" Tag="on"/>
                        <ComboBoxItem Content="Tắt" Tag="off"/>
                      </ComboBox>
                      <TextBlock Name="AboutLiteInfo" Style="{StaticResource Hint}" VerticalAlignment="Center" Margin="12,0,0,0" TextWrapping="Wrap" MaxWidth="420"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
                      <TextBlock Text="Ngôn ngữ:" Width="80" VerticalAlignment="Center" Foreground="#8B95A3" Margin="0,0,10,0"/>
                      <ComboBox Name="AboutLangCombo" Width="200">
                        <ComboBoxItem Content="Tiếng Việt" Tag="vi"/>
                        <ComboBoxItem Content="English" Tag="en"/>
                      </ComboBox>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
                      <TextBlock Text="Giao diện:" Width="80" VerticalAlignment="Center" Foreground="#8B95A3" Margin="0,0,10,0"/>
                      <ComboBox Name="AboutThemeCombo" Width="200">
                        <ComboBoxItem Content="Theo Windows (mặc định)" Tag="auto"/>
                        <ComboBoxItem Content="Sáng" Tag="light"/>
                        <ComboBoxItem Content="Tối" Tag="dark"/>
                      </ComboBox>
                    </StackPanel>
                    <CheckBox Name="AboutAutoUpdChk" Margin="0,12,0,0" Content="Tự kiểm tra bản mới khi mở LAWindows (tối đa mỗi giờ một lần)"/>
                    <CheckBox Name="AboutStatsChk" Margin="0,8,0,0" Content="Gửi thống kê ẩn danh để đếm số máy đang dùng LAWindows"/>
                    <TextBlock Name="AboutStatsInfo" Style="{StaticResource Hint}" Margin="26,3,0,0" TextWrapping="Wrap" MaxWidth="640" Text="Mỗi ngày tối đa một lần: mã máy ngẫu nhiên (không lấy từ phần cứng), phiên bản LAWindows, bản Windows, dung lượng RAM, số luồng CPU, ngôn ngữ. Không gửi tên máy, tên người dùng hay dữ liệu cá nhân."/>
                  </StackPanel>
                </DockPanel>
              </Border>

              <TextBlock Text="Đơn vị phát triển" Style="{StaticResource H2}" HorizontalAlignment="Left" Margin="2,4,0,8"/>
              <Border Style="{StaticResource Panel}" Padding="20" Margin="0,0,0,12">
                <StackPanel>
                  <DockPanel Margin="0,0,0,10">
                    <Border DockPanel.Dock="Left" Width="52" Height="52" CornerRadius="10" Background="White" Padding="4" Margin="0,0,14,0">
                      <Image Name="CreatorLogo" RenderOptions.BitmapScalingMode="HighQuality"/>
                    </Border>
                    <StackPanel VerticalAlignment="Center">
                      <TextBlock Text="Linh Anh Digital" FontSize="18" FontWeight="Bold" Foreground="#F3F4F6"/>
                      <TextBlock Text="“Xây nền tảng số – Mở lối tăng trưởng.”" FontStyle="Italic" Foreground="#2DD4BF" Margin="0,2,0,0"/>
                    </StackPanel>
                  </DockPanel>
                  <TextBlock TextWrapping="Wrap" Foreground="#C4CAD3" LineHeight="20">LAWindows được Linh Anh Digital lên ý tưởng và phát triển, với mong muốn giúp máy tính Windows của người Việt chạy nhanh, gọn và sạch hơn mà không cần nhiều kiến thức kỹ thuật. Linh Anh Digital đồng hành cùng cá nhân và doanh nghiệp trong <Bold>thiết kế website</Bold>, <Bold>SEO</Bold> và <Bold>Digital Marketing</Bold>, ứng dụng công nghệ và AI để giải quyết bài toán thực tế.</TextBlock>
                  <WrapPanel Margin="0,12,0,4">
                    <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="https://linhanhdigital.com">🌐 linhanhdigital.com</Hyperlink></TextBlock>
                    <TextBlock Margin="0,0,22,6" Foreground="#C4CAD3">📞 0328 083 886</TextBlock>
                    <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="https://zalo.me/0328083886">💬 Zalo</Hyperlink></TextBlock>
                    <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="mailto:hotro@linhanhdigital.com">✉ hotro@linhanhdigital.com</Hyperlink></TextBlock>
                    <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="https://www.facebook.com/linhanhdigital/">📘 Facebook</Hyperlink></TextBlock>
                    <TextBlock Margin="0,0,22,6"><Hyperlink NavigateUri="https://www.tiktok.com/@linhanhdigital">🎵 TikTok @linhanhdigital</Hyperlink></TextBlock>
                  </WrapPanel>
                  <TextBlock Foreground="#8B95A3" FontSize="12">📍 Kim Ngọc 1, Bắc Tiên Hưng, Hưng Yên  ·  🕗 Thứ Hai – Thứ Bảy, 8:00 – 17:30</TextBlock>
                </StackPanel>
              </Border>

              <TextBlock Text="Lưu ý" Style="{StaticResource H2}" HorizontalAlignment="Left" Margin="2,4,0,8"/>
              <TextBlock TextWrapping="Wrap" Style="{StaticResource Hint}" LineHeight="19" Margin="2,0,0,12">LAWindows thay đổi cài đặt hệ thống nên hãy tạo điểm khôi phục (trang Sao lưu &amp; khôi phục) trước khi tinh chỉnh hay xóa driver. File bị xóa được chuyển vào Thùng rác và registry được sao lưu thành file .reg trước khi xóa. Mọi dữ liệu nằm trên máy này; LAWindows chỉ kết nối GitHub để kiểm tra bản mới, tải từ winget / GitHub / Microsoft khi bạn cài phần mềm hoặc thành phần Windows, và gửi thống kê ẩn danh mỗi ngày một lần (tắt được ở mục trên).</TextBlock>
              <TextBlock Foreground="#8B95A3" FontSize="12" Margin="2,0,0,0">© 2026 LAWindows · Ý tưởng &amp; phát triển bởi <Hyperlink NavigateUri="https://linhanhdigital.com">Linh Anh Digital</Hyperlink> · Mã nguồn theo giấy phép MIT</TextBlock>
            </StackPanel>
          </ScrollViewer>
        </TabItem>
      </TabControl>
    </DockPanel>
  </Grid>
</Window>
'@

[xml]$leftoverXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="Phần sót lại sau khi gỡ" Width="1100" Height="600" WindowStartupLocation="CenterOwner" Background="#12151B" Foreground="#E5E7EB" FontFamily="Segoe UI" FontSize="13">
  <DockPanel Margin="16">
    <TextBlock DockPanel.Dock="Top" TextWrapping="Wrap" Foreground="#C4CAD3" Margin="0,0,0,10">
      Mục độ tin cậy <Run FontWeight="SemiBold" Foreground="#4ADE80">Cao</Run> được chọn sẵn. Hãy xem kỹ mục <Run FontWeight="SemiBold" Foreground="#FBBF24">Trung bình</Run> và <Run FontWeight="SemiBold" Foreground="#F87171">Thấp</Run> trước khi chọn.
      File và thư mục được chuyển vào Thùng rác; registry, dịch vụ và tác vụ được sao lưu trước khi xóa.
    </TextBlock>
    <StackPanel DockPanel.Dock="Bottom" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,12,0,0">
      <TextBlock Name="LoSummary" VerticalAlignment="Center" Margin="0,0,16,0" Foreground="#8B95A3"/>
      <Button Name="LoSelectHigh" Content="Chỉ chọn mục Cao" Padding="14,7" Margin="0,0,8,0"/>
      <Button Name="LoDelete" Content="Xóa mục đã chọn" Padding="14,7" Margin="0,0,8,0" Background="#B91C1C" BorderBrush="#B91C1C" Foreground="White" FontWeight="SemiBold"/>
      <Button Name="LoClose" Content="Đóng" Padding="14,7"/>
    </StackPanel>
    <DataGrid Name="LoGrid">
      <DataGrid.Columns>
        <DataGridTemplateColumn Width="40" CellTemplate="{StaticResource CheckCell}"/>
        <DataGridTextColumn Header="Tin cậy" Binding="{Binding Group}" Width="90"/>
        <DataGridTextColumn Header="Loại" Binding="{Binding Kind}" Width="85"/>
        <DataGridTextColumn Header="Đường dẫn" Binding="{Binding Path, Mode=OneWay}" Width="2*"/>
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
        Background="#12151B" Foreground="#E5E7EB" FontFamily="Segoe UI" FontSize="13">
  <StackPanel Margin="20">
    <TextBlock Name="SchStatus" TextWrapping="Wrap" FontWeight="SemiBold" Margin="0,0,0,14"/>
    <Grid>
      <Grid.ColumnDefinitions><ColumnDefinition Width="110"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
      <Grid.RowDefinitions><RowDefinition/><RowDefinition/><RowDefinition/></Grid.RowDefinitions>
      <TextBlock Text="Tần suất:" VerticalAlignment="Center" Margin="0,0,0,8"/>
      <ComboBox Name="SchFreq" Grid.Column="1" Margin="0,0,0,8"/>
      <TextBlock Text="Vào ngày:" Grid.Row="1" VerticalAlignment="Center" Margin="0,0,0,8"/>
      <ComboBox Name="SchDay" Grid.Row="1" Grid.Column="1" Margin="0,0,0,8"/>
      <TextBlock Text="Lúc (giờ:phút):" Grid.Row="2" VerticalAlignment="Center"/>
      <TextBox Name="SchTime" Grid.Row="2" Grid.Column="1" Width="80" HorizontalAlignment="Left" Padding="6,4" Text="12:00"/>
    </Grid>
    <TextBlock Name="SchItems" TextWrapping="Wrap" Foreground="#C4CAD3" Margin="0,14,0,0"/>
    <TextBlock TextWrapping="Wrap" Foreground="#8B95A3" Margin="0,10,0,0"
               Text="Lịch dùng các mục đang được tick ở tab Dọn rác. Tác vụ chỉ chạy khi bạn đang đăng nhập; nếu máy tắt đúng giờ hẹn, nó sẽ chạy bù khi bật máy. Ứng dụng đang mở (trình duyệt…) sẽ được bỏ qua lần đó. Bản chạy tự động được chép vào C:\Program Files\LAWindows để phần mềm khác không sửa được; khi cập nhật LAWindows, hãy bấm Lưu lịch lại."/>
    <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,18,0,0">
      <Button Name="SchSave" Content="Lưu lịch" Padding="14,6" Margin="0,0,8,0" Background="#0D9488" BorderBrush="#0D9488" Foreground="White" FontWeight="SemiBold"/>
      <Button Name="SchRunNow" Content="Chạy ngay" Padding="14,6" Margin="0,0,8,0"/>
      <Button Name="SchDelete" Content="Xóa lịch" Padding="14,6" Margin="0,0,8,0"/>
      <Button Name="SchClose" Content="Đóng" Padding="14,6"/>
    </StackPanel>
  </StackPanel>
</Window>
'@

[xml]$credXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Lưu thông tin đăng nhập máy chủ" Width="460" SizeToContent="Height" WindowStartupLocation="CenterOwner" ResizeMode="NoResize"
        Background="#12151B" Foreground="#E5E7EB" FontFamily="Segoe UI" FontSize="13" ShowInTaskbar="False">
  <StackPanel Margin="22,18">
    <TextBlock TextWrapping="Wrap" Foreground="#9CA3AF" Margin="0,0,0,14" LineHeight="19" Text="Lưu tài khoản Windows của máy chủ (máy cắm máy in hoặc chia sẻ thư mục) vào Windows Credential để máy này không bị hỏi mật khẩu hay báo 'Access is denied'."/>
    <TextBlock Text="Tên máy hoặc IP của máy chủ" Margin="0,0,0,5"/>
    <TextBox Name="CrTarget" Margin="0,0,0,12"/>
    <TextBlock Text="Tên đăng nhập trên máy chủ (vd KETOAN-PC\admin)" Margin="0,0,0,5"/>
    <TextBox Name="CrUser" Margin="0,0,0,12"/>
    <TextBlock Text="Mật khẩu" Margin="0,0,0,5"/>
    <PasswordBox Name="CrPass" Margin="0,0,0,18"/>
    <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
      <Button Name="CrSave" Content="Lưu" Style="{StaticResource Primary}" Padding="20,6"/>
      <Button Name="CrClose" Content="Đóng" Margin="0" Padding="16,6"/>
    </StackPanel>
  </StackPanel>
</Window>
'@

[xml]$accXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Thêm tài khoản" Width="420" SizeToContent="Height" WindowStartupLocation="CenterOwner" ResizeMode="NoResize"
        Background="#12151B" Foreground="#E5E7EB" FontFamily="Segoe UI" FontSize="13" ShowInTaskbar="False">
  <StackPanel Margin="22,18">
    <TextBlock Name="AcHint" TextWrapping="Wrap" Foreground="#9CA3AF" Margin="0,0,0,14" LineHeight="19" Text="Tạo tài khoản cục bộ (không cần email Microsoft). Để trống mật khẩu nếu không muốn đặt."/>
    <StackPanel Name="AcNameRow">
      <TextBlock Text="Tên tài khoản" Margin="0,0,0,5"/>
      <TextBox Name="AcName" Margin="0,0,0,12" MaxLength="20"/>
    </StackPanel>
    <TextBlock Text="Mật khẩu" Margin="0,0,0,5"/>
    <PasswordBox Name="AcPass" Margin="0,0,0,12"/>
    <TextBlock Text="Nhập lại mật khẩu" Margin="0,0,0,5"/>
    <PasswordBox Name="AcPass2" Margin="0,0,0,12"/>
    <CheckBox Name="AcAdmin" Content="Cấp quyền Administrator" Margin="0,0,0,18"/>
    <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
      <Button Name="AcOk" Content="Tạo" Style="{StaticResource Primary}" Padding="20,6"/>
      <Button Name="AcCancel" Content="Đóng" Margin="0" Padding="16,6"/>
    </StackPanel>
  </StackPanel>
</Window>
'@

# ---- Giao dien Sang / Toi: mac dinh theo Windows (Cai dat > Ca nhan hoa > Mau > Che do ung dung) ----
# XAML viet theo bang mau toi; giao dien sang doi tung ma mau theo bang duoi luc nap.
$script:TWThemeMode = [string](Get-TWSettings).theme
if ($script:TWThemeMode -notin 'light', 'dark') { $script:TWThemeMode = 'auto' }
if ($env:LAWINDOWS_THEME -in 'light', 'dark') { $script:TWThemeMode = $env:LAWINDOWS_THEME }   # dung khi kiem thu
function Test-TWWindowsLight {
    try { return ((Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -ErrorAction Stop).AppsUseLightTheme -ne 0) } catch { return $true }
}
$script:TWLight = if ($script:TWThemeMode -eq 'auto') { [bool](Test-TWWindowsLight) } else { $script:TWThemeMode -eq 'light' }
$script:TWLightMap = @{
    # nen
    '#12151B' = '#F3F5F8'; '#0D1015' = '#FFFFFF'; '#0F1217' = '#FFFFFF'; '#1A1E25' = '#FFFFFF'; '#161A20' = '#FFFFFF'; '#161A21' = '#F6F8FB'
    '#1D2129' = '#FFFFFF'; '#1F242C' = '#F1F4F8'; '#1F242D' = '#EEF2F6'; '#222731' = '#FFFFFF'; '#222833' = '#EEF2F6'; '#161B22' = '#EEF2F6'
    # vien, duong ke
    '#242932' = '#E8ECF1'; '#20252D' = '#E2E8F0'; '#1A1F27' = '#E5E9EF'; '#232832' = '#E8ECF1'; '#262C36' = '#DDE3EA'; '#2A303B' = '#E2E8F0'
    '#343B47' = '#CBD5E1'; '#363E4B' = '#D0D7E2'; '#353C48' = '#CBD5E1'; '#3B4452' = '#94A3B8'; '#374151' = '#CBD5E1'; '#4B5563' = '#9CA3AF'
    # nen xanh ngoc khi chon
    '#123A38' = '#D5F5EF'; '#134E4A' = '#CCFBF1'; '#17504C' = '#99F6E4'; '#142527' = '#E6FAF7'; '#132628' = '#E0F7F4'
    # chu
    '#E5E7EB' = '#1F2937'; '#F3F4F6' = '#111827'; '#C4CAD3' = '#374151'; '#AEB5C0' = '#4B5563'; '#9CA3AF' = '#6B7280'; '#8B95A3' = '#64748B'
    '#F0FDFA' = '#134E4A'; '#2DD4BF' = '#0D9488'; '#5EEAD4' = '#0F766E'
    # trang thai
    '#F87171' = '#DC2626'; '#FCA5A5' = '#B91C1C'; '#3B1A1D' = '#FEE2E2'; '#7F1D1D' = '#FCA5A5'; '#3B1F24' = '#FEE2E2'; '#EF4444' = '#DC2626'
    '#4ADE80' = '#16A34A'; '#22C55E' = '#16A34A'; '#FBBF24' = '#D97706'; '#F59E0B' = '#D97706'; '#38BDF8' = '#0284C7'
}
function TWC([string]$c) {
    if ($script:TWLight) { $m = $script:TWLightMap[$c.ToUpperInvariant()]; if ($m) { return $m } }
    return $c
}
if ($script:TWLight) {
    foreach ($v in 'themeXaml', 'xaml', 'leftoverXaml', 'scheduleXaml', 'credXaml', 'accXaml') {
        $txt = [regex]::Replace((Get-Variable -Name $v -ValueOnly).OuterXml, '#[0-9A-Fa-f]{6}(?![0-9A-Fa-f])', [Text.RegularExpressions.MatchEvaluator] { param($m) TWC $m.Value })
        Set-Variable -Name $v -Value ([xml]$txt)
    }
}

# Ngon ngu: dich chu trong XAML luc nap (thuoc tinh Text / Content / Header / ToolTip / Title va noi dung chu),
# chuoi lay qua Binding thi dich luc hien thi bang TrConverter (gia tri goc tieng Viet giu nguyen cho logic).
function Convert-TWXamlLanguage([xml]$Doc) {
    $attrs = @('Text', 'Content', 'Header', 'ToolTip', 'Title', 'Tag.Text')
    $asm = [LAWindows.TrConverter].Assembly.GetName().Name
    $conv = '{x:Static tw:TrConverter.Instance}'
    $used = $false
    foreach ($el in $Doc.SelectNodes('//*')) {
        foreach ($a in @($el.Attributes)) {
            $bindAttr = ($a.Name -in $attrs) -or ($a.Name -eq 'Binding' -and $el.LocalName -eq 'DataGridTextColumn')
            if (-not $bindAttr) { continue }
            $v = $a.Value   # cot ten file / duong dan cua nguoi dung ghi 'Mode=OneWay' de khoi bi dich
            if ($v -match '^\{Binding(\s+[^,}]+)?\}$') {
                $a.Value = $v.Substring(0, $v.Length - 1) + $(if ($v -eq '{Binding}') { ' ' } else { ', ' }) + "Converter=$conv}"
                $a.Value = $a.Value -replace '^\{Binding ,', '{Binding '
                $used = $true
            } elseif ($a.Name -ne 'Binding' -and -not $v.StartsWith('{')) {
                $a.Value = [LAWindows.I18n]::T($v)
            }
        }
        # <Setter Property="Content" Value="Cai"/>: chu hien thi (khong dong vao DataTrigger Value: so sanh du lieu goc)
        if ($el.LocalName -eq 'Setter' -and $el.GetAttribute('Property') -in 'Content', 'Text', 'ToolTip', 'Header') {
            $v = $el.GetAttribute('Value'); if ($v -and -not $v.StartsWith('{')) { $el.SetAttribute('Value', [LAWindows.I18n]::T($v)) }
        }
        foreach ($n in @($el.ChildNodes)) { if ($n.NodeType -eq 'Text') { $n.Value = [LAWindows.I18n]::T($n.Value) } }
    }
    if ($used) {
        $Doc.DocumentElement.SetAttribute('xmlns:tw', "clr-namespace:LAWindows;assembly=$asm")
        if (-not $Doc.DocumentElement.HasAttribute('xmlns:x')) { $Doc.DocumentElement.SetAttribute('xmlns:x', 'http://schemas.microsoft.com/winfx/2006/xaml') }
    }
}
if ([LAWindows.I18n]::On) {
    foreach ($v in 'themeXaml', 'xaml', 'leftoverXaml', 'scheduleXaml', 'credXaml', 'accXaml') {
        Convert-TWXamlLanguage (Get-Variable -Name $v -ValueOnly)   # sua tai cho (khong gan lai: PowerShell trai XmlDocument thanh cac nut con)
    }
}

try {
    # Theme dung chung cho cua so chinh va moi hop thoai: nap vao tai nguyen cua Application
    if (-not [System.Windows.Application]::Current) { [void](New-Object System.Windows.Application) }
    $script:TWTheme = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $themeXaml))
    [System.Windows.Application]::Current.Resources.MergedDictionaries.Add($script:TWTheme)
    $window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
}
catch { [System.Windows.MessageBox]::Show("Không mở được giao diện LAWindows:`n" + $_.Exception.Message, 'LAWindows', 'OK', 'Error') | Out-Null; exit 1 }
$ui = @{}
foreach ($node in $xaml.SelectNodes('//*[@Name]')) { $ui[$node.Name] = $window.FindName($node.Name) }
# Thanh tieu de toi (Windows 10 1809+ / 11) cho dong bo voi giao dien
function Set-TWDarkTitle($Win) {
    if ($script:TWLight) { return }
    $Win.Add_SourceInitialized({ param($s, $e) try { [LAWindows.Native]::DarkTitleBar((New-Object System.Windows.Interop.WindowInteropHelper $s).Handle, 0x0015100D) } catch {} })
}
Set-TWDarkTitle $window

# Vua man hinh nho (vd laptop 1366x768)
$wa = [System.Windows.SystemParameters]::WorkArea
$window.Width = [Math]::Min($window.Width, $wa.Width - 16); $window.Height = [Math]::Min($window.Height, $wa.Height - 16)
$window.MinWidth = [Math]::Min($window.MinWidth, $wa.Width - 16); $window.MinHeight = [Math]::Min($window.MinHeight, $wa.Height - 16)
# Thanh tac vu: hien bieu tuong LAWindows thay cho powershell.exe; ghim vao thanh tac vu thi mo bang LAWindows.exe
$script:TWAppId = 'LinhAnhDigital.LAWindows'
try { [LAWindows.Native]::SetProcessAppId($script:TWAppId) } catch {}
$window.Add_SourceInitialized({
    try {
        $exe = Join-Path $here 'LAWindows.exe'
        $cmd = if (Test-Path -LiteralPath $exe) { '"' + $exe + '"' } else { '' }
        $icon = if ($cmd) { "$exe,0" } else { '' }
        [LAWindows.Native]::SetWindowAppId((New-Object System.Windows.Interop.WindowInteropHelper $window).Handle, $script:TWAppId, $cmd, $icon, 'LAWindows')
    } catch {}
})
# Bieu tuong: doc het vao bo nho de khong giu file mo (giu file thi tu cap nhat khong ghi de duoc)
$icoPath = Join-Path $here 'data\LAWindows.ico'
if (Test-Path -LiteralPath $icoPath) {
    try {
        $ms = New-Object IO.MemoryStream (, [IO.File]::ReadAllBytes($icoPath))
        $window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create($ms, 'None', 'OnLoad')
    } catch {}
}
$ui.SubTitle.Text = TT $("Phiên bản $(Get-TWVersion)")
$ui.AboutVersion.Text = TT $("Phiên bản $(Get-TWVersion) · Windows 10/11 · Phát triển bởi Linh Anh Digital")
# Logo: doc vao bo nho (OnLoad) de khong khoa file khi tu cap nhat thay thu muc data
# logo.png la bieu tuong cua app, linh-anh-digital.png la logo thuong hieu
foreach ($l in @(@('logo.png', 'HeaderLogo', 'AboutLogo'), @('linh-anh-digital.png', 'CreatorLogo'))) {
    $logoPath = Join-Path $here "data\$($l[0])"
    if (-not (Test-Path -LiteralPath $logoPath)) { continue }
    try {
        $bi = New-Object System.Windows.Media.Imaging.BitmapImage
        $bi.BeginInit(); $bi.CacheOption = 'OnLoad'; $bi.UriSource = [Uri]$logoPath; $bi.EndInit(); $bi.Freeze()
        foreach ($n in $l[1..($l.Count - 1)]) { $ui[$n].Source = $bi }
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
    if ($script:PrnLogOn) { $ui.PrnLog.AppendText($line + [Environment]::NewLine); $ui.PrnLog.ScrollToEnd() }
}
$script:TWProgressHandler = {
    param($text, $percent)
    if ($text) { $ui.StatusText.Text = TT $($text) }
    if ($percent -ge 0) { $ui.Progress.IsIndeterminate = $false; $ui.Progress.Value = [Math]::Min(100, $percent) } else { $ui.Progress.IsIndeterminate = $true }
}

function Start-Busy([string]$Text) {
    $script:Busy = $true; $script:TWCancel = $false
    $ui.Tabs.IsEnabled = $false; $ui.NavList.IsEnabled = $false; $ui.CancelButton.IsEnabled = $true
    $ui.Progress.Visibility = 'Visible'; $ui.Progress.IsIndeterminate = $true
    $ui.StatusText.Text = TT $Text
    $script:PumpWatch.Restart(); & $script:TWPumpHandler
}
function Stop-Busy([string]$Text = 'Sẵn sàng') {
    $script:Busy = $false
    $ui.Tabs.IsEnabled = $true; $ui.NavList.IsEnabled = $true; $ui.CancelButton.IsEnabled = $false
    $ui.Progress.Visibility = 'Collapsed'
    $ui.StatusText.Text = TT $Text
}
function Show-Msg([string]$Text, [string]$Buttons = 'OK', [string]$Icon = 'Information', $Owner = $window) {
    return [System.Windows.MessageBox]::Show($Owner, (TT $Text), 'LAWindows', $Buttons, $Icon)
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
    $c = @(Get-Checked $Collection)   # mot dong: TWRow co thuoc tinh Count rieng, khong boc @() se bi hieu la khong tick gi
    if ($c.Count -gt 0) { return $c }
    return @($Grid.SelectedItems | ForEach-Object { $_ })
}

function Format-List([object[]]$Names, [int]$Max = 12) {
    $lines = @($Names | Select-Object -First $Max | ForEach-Object { $n = [string]$_; '  • ' + $(if ($n -match '[a-zA-Z]:\\|\.[a-zA-Z0-9]{2,5}$') { $n } else { TT $n }) })   # ten file / duong dan: giu nguyen, khong dich
    if ($Names.Count -gt $Max) { $lines += "  … và $($Names.Count - $Max) mục khác" }
    return ($lines -join "`n")
}

$ui.CancelButton.Add_Click({ $script:TWCancel = $true; $ui.StatusText.Text = TT $('Đang dừng…') })
$window.Add_Closing({ param($s, $e) if ($script:Busy) { $e.Cancel = $true; $script:TWCancel = $true; $ui.StatusText.Text = TT $('Đang dừng thao tác, vui lòng chờ rồi đóng lại.') } })

$ui.SysInfo.Text = TT $(Get-TWWindowsCaption)
if (Test-TWAdmin) { $ui.AdminInfo.Text = TT $('Quyền Administrator'); $ui.AdminDot.Fill = (TWC '#22C55E') }
else { $ui.AdminInfo.Text = TT $('Không có quyền Admin'); $ui.AdminDot.Fill = (TWC '#F59E0B'); $ui.AdminInfo.ToolTip = TT $('Một số chức năng bị khóa. Mở lại LAWindows bằng Run as administrator.') }

# ================= Dieu huong: menu ben trai -> trang -> tab con =================
$script:SubOf = [ordered]@{ PageDash = 'SubDash'; PageClean = 'SubClean'; PageOpt = 'SubOpt'; PageApps = 'SubApps'; PageFix = 'SubFix'; PageSetup = 'SubSetup' }
$script:PageOfTab = @{}
foreach ($p in $script:SubOf.Keys) {
    $sub = $ui[$script:SubOf[$p]]
    if ($sub.SelectedIndex -lt 0) { $sub.SelectedIndex = 0 }
    foreach ($it in $sub.Items) { if ($it.Name) { $script:PageOfTab[[string]$it.Name] = $p } }
}
$script:PageInfo = @{
    PageDash  = @('Tổng quan', 'Cấu hình, mức dùng tài nguyên và sức khỏe của máy')
    PageClean = @('Dọn dẹp', 'Dọn rác, phân tích dung lượng, file trùng, lối tắt hỏng, bản Windows và driver cũ')
    PageOpt   = @('Tối ưu', 'Gói tối ưu tự động, tinh chỉnh Windows, khởi động, dịch vụ và tiến trình – mục nào cũng hoàn tác được')
    PageApps  = @('Thư viện phần mềm', 'Cài, cập nhật và gỡ phần mềm')
    PageFix   = @('Sửa lỗi', 'Sửa lỗi Windows, mạng và máy in bằng công cụ có sẵn của Windows')
    PageMaint = @('Sao lưu & khôi phục', 'Điểm khôi phục, sao lưu driver, mật khẩu Wi-Fi và cấu hình LAWindows')
    PageSetup = @('Thiết lập', 'Định danh máy, tài khoản, cá nhân hóa, pin & nguồn và bản quyền Windows / Office')
    PageLog   = @('Nhật ký', 'Mọi thao tác LAWindows đã làm trong phiên này')
    PageAbout = @('Giới thiệu', 'Thông tin phiên bản, cập nhật và tác giả')
}
# Tab dang hien (tab con neu trang co tab con)
function Get-ActiveLeaf {
    $pg = $ui.Tabs.SelectedItem
    if (-not $pg) { return $null }
    $n = [string]$pg.Name
    if ($script:SubOf.Contains($n)) {
        $sub = $ui[$script:SubOf[$n]]
        $it = if ($sub.SelectedItem) { $sub.SelectedItem } else { $sub.Items[0] }
        return [string]$it.Name
    }
    return $n
}
# Mo mot trang (PageX) hoac mot tab con (TabX)
function Show-TWPage([string]$Name) {
    $page = if ($script:PageOfTab.ContainsKey($Name)) { $script:PageOfTab[$Name] } else { $Name }
    if ($page -ne $Name -and $ui[$Name]) { $ui[$script:SubOf[$page]].SelectedItem = $ui[$Name] }
    foreach ($it in $ui.NavList.Items) { if ([string]$it.Tag -eq $page) { $ui.NavList.SelectedItem = $it } }
    if ($ui[$page]) { $ui.Tabs.SelectedItem = $ui[$page] }
}
$ui.NavList.Add_SelectionChanged({
    $it = $ui.NavList.SelectedItem
    if (-not $it) { return }
    $p = [string]$it.Tag
    $ui.Tabs.SelectedItem = $ui[$p]
    $info = $script:PageInfo[$p]
    if ($info) { $ui.PageTitle.Text = TT $($info[0]); $ui.PageSub.Text = TT $($info[1]) }
})

# Nut "chip" (RadioButton kieu vien tron) dung cho bo loc
function New-TWChip([string]$Text, [string]$GroupName, $Tag, [bool]$Checked, [scriptblock]$OnChecked) {
    $rb = New-Object System.Windows.Controls.RadioButton
    $rb.Style = $window.FindResource('Chip'); $rb.GroupName = $GroupName; $rb.Content = TT $($Text); $rb.Tag = $Tag; $rb.IsChecked = $Checked
    $rb.Add_Checked($OnChecked)
    return $rb
}
function Select-TWFolder([string]$Desc) {
    $fb = New-Object System.Windows.Forms.FolderBrowserDialog
    $fb.Description = $Desc
    if ($fb.ShowDialog() -eq 'OK') { return $fb.SelectedPath }
    return $null
}
function Test-NeedAdmin {
    if (Test-TWAdmin) { return $false }
    [void](Show-Msg 'Cần mở LAWindows bằng quyền Administrator để dùng chức năng này.' 'OK' 'Warning')
    return $true
}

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
    $rows = @(Get-Checked $script:CleanerRows)
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn ít nhất một mục.'); return }
    Start-Busy 'Đang quét…'
    $total = Invoke-CleanerScanRows $rows
    $ui.CleanSummary.Text = TT $("Có thể giải phóng khoảng $(Format-TWSize $total)")
    Write-TWLog "Quét xong: có thể giải phóng $(Format-TWSize $total)"
} })

$ui.CleanRunBtn.Add_Click({ Invoke-UI {
    $rows = @(Get-Checked $script:CleanerRows)
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn ít nhất một mục.'); return }
    $notScanned = @($rows | Where-Object { -not $_.Tag2 })
    if ($notScanned) { Start-Busy 'Đang quét trước khi dọn…'; [void](Invoke-CleanerScanRows $notScanned); Stop-Busy; if ($script:TWCancel) { $ui.StatusText.Text = TT 'Đã dừng'; return } }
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
        $r.Tag2 = $null; $r.Size = [Math]::Max([long]0, [long]($r.Size - $res.Freed))
    }
    $ui.CleanSummary.Text = TT $("Đã giải phóng $(Format-TWSize $freed)")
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
$ui.AppSearch.Add_TextChanged({ $script:AppView.Refresh(); $ui.AppCount.Text = TT $("$($ui.AppGrid.Items.Count) / $($script:AppRows.Count) ứng dụng") })

function Update-AppList {
    Start-Busy 'Đang đọc danh sách ứng dụng…'
    $apps = Get-TWInstalledApps -IncludeSystem:([bool]$ui.ShowSystem.IsChecked) -IncludeStore:([bool]$ui.ShowStore.IsChecked)
    $script:AllApps = @($apps | ForEach-Object { $_ })
    $script:AppRows.Clear()
    foreach ($a in ($script:AllApps | Sort-Object Name)) {
        $r = New-Row
        $r.Name = $a.Name; $r.Publisher = $a.Publisher; $r.Version = $a.Version; $r.Kind = $a.InstallerType
        if ($a.SizeBytes -gt 0) { $r.Size = [long]$a.SizeBytes; $r.HasSize = $true }
        if ($a.InstallDate) { $r.SortKey = $a.InstallDate.Ticks }
        $r.Extra = if ($a.InstallDate) { $a.InstallDate.ToString('dd/MM/yyyy') } else { '' }
        $r.Status = $a.FriendlyNote
        $r.Path = if ($a.InstallLocation) { "Thư mục: $($a.InstallLocation)    |    Gỡ: $($a.UninstallString)" } else { "Gỡ: $($a.UninstallString)$($a.PackageFullName)" }
        $r.Tag = $a
        $script:AppRows.Add($r)
    }
    $ui.AppCount.Text = TT $("$($ui.AppGrid.Items.Count) / $($script:AppRows.Count) ứng dụng")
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
    $summary.Text = TT $("$($rows.Count) mục tìm thấy")
    $dlg.FindName('LoClose').Add_Click({ $dlg.Close() })
    $dlg.FindName('LoSelectHigh').Add_Click({ foreach ($r in $rows) { $r.Selected = ($r.Group -eq 'Cao') } })
    $loDel = $dlg.FindName('LoDelete')
    $loDel.Add_Click({
        $sel = @($rows | Where-Object { $_.Selected -and $_.Status -ne 'Đã xóa' })
        if (-not $sel) { [void](Show-Msg 'Chưa chọn mục nào.' 'OK' 'Information' $dlg); return }
        $risky = @($sel | Where-Object { $_.Group -ne 'Cao' })
        $msg = "Xóa $($sel.Count) mục đã chọn?"
        if ($risky) { $msg += "`n`nTrong đó có $($risky.Count) mục độ tin cậy Trung bình/Thấp:`n" + (Format-List @($risky | ForEach-Object { $_.Path }) 8) }
        if ((Show-Msg $msg 'YesNo' 'Warning' $dlg) -ne 'Yes') { return }
        $ok = 0; $loDel.IsEnabled = $false   # dang xoa: khong nhan them lan bam nua
        try {
            foreach ($r in $sel) {
                Invoke-TWPump
                if (Remove-TWLeftover $r.Tag) { $r.Status = 'Đã xóa'; $r.Selected = $false; $ok++ } else { $r.Status = 'Lỗi' }
            }
        } finally { $loDel.IsEnabled = $true }
        $summary.Text = TT $("Đã xóa $ok / $($sel.Count) mục")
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
    $rows = @(Get-Targets $ui.AppGrid $script:AppRows)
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
    $rows = @(Get-Targets $ui.StartupGrid $script:StartupRows)
    if (-not $rows) { [void](Show-Msg 'Hãy chọn mục khởi động.'); return }
    $fail = @($rows | Where-Object { -not (Set-TWStartupEnabled $_.Tag $Enabled) })
    Update-StartupList
    if ($fail) { [void](Show-Msg ("Không đổi được các mục sau, xem trang Nhật ký để biết lý do:`n" + (Format-List @($fail | ForEach-Object { $_.Name }))) 'OK' 'Warning') }
}
$ui.StartDisableBtn.Add_Click({ Invoke-UI { Set-StartupRows $false } })
$ui.StartEnableBtn.Add_Click({ Invoke-UI { Set-StartupRows $true } })
$ui.StartRefreshBtn.Add_Click({ Invoke-UI { Update-StartupList } })
$ui.StartDeleteBtn.Add_Click({ Invoke-UI {
    $rows = @(Get-Targets $ui.StartupGrid $script:StartupRows)
    if (-not $rows) { [void](Show-Msg 'Hãy chọn mục khởi động.'); return }
    $store = @($rows | Where-Object { $_.Tag.Kind -eq 'Store' }); $rows = @($rows | Where-Object { $_.Tag.Kind -ne 'Store' })
    if ($store) { [void](Show-Msg ("Ứng dụng Store không có mục riêng để xóa. Bấm Tắt để ứng dụng không chạy cùng Windows, hoặc gỡ ở trang Gỡ ứng dụng:`n" + (Format-List @($store | ForEach-Object { $_.Name })))) }
    if (-not $rows) { return }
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
foreach ($t in (Get-TWTweakDefinitions)) {
    $r = New-Row; $r.Name = $t.name; $r.Group = $t.group; $r.Description = $t.desc; $r.Tag = $t
    $r.Extra = if ($t.recommended) { '★' } else { '' }
    $script:TweakRows.Add($r)
}
$script:TweakCats = [ordered]@{
    'Tất cả'         = @()
    'Giao diện'      = @('Giao diện & tiện dụng')
    'Hiệu năng'      = @('Hiệu năng')
    'Bảo mật'        = @('Bảo mật')
    'Riêng tư'       = @('Quyền riêng tư', 'Quảng cáo & gợi ý', 'AI')
    'Windows Update' = @('Windows Update')
}
$script:TweakFilter = 'Tất cả'
$script:TweakView = [System.Windows.Data.CollectionViewSource]::GetDefaultView($script:TweakRows)
$script:TweakView.Filter = [Predicate[object]] { param($row) $g = $script:TweakCats[$script:TweakFilter]; return (-not $g -or $g -contains $row.Group) }
$ui.TweakGrid.ItemsSource = $script:TweakView
foreach ($k in $script:TweakCats.Keys) {
    $g = $script:TweakCats[$k]
    $n = if ($g.Count) { @($script:TweakRows | Where-Object { $g -contains $_.Group }).Count } else { $script:TweakRows.Count }
    if (-not $n) { continue }
    [void]$ui.TweakFilters.Children.Add((New-TWChip "$k ($n)" 'tweakcat' $k ($k -eq 'Tất cả') { param($s, $e) $script:TweakFilter = [string]$s.Tag; $script:TweakView.Refresh() }))
}
function Get-VisibleTweaks { return @($script:TweakView | ForEach-Object { $_ }) }
function Update-TweakStatus { $st = Read-TWState; foreach ($r in $script:TweakRows) { Invoke-TWPump; $r.Status = Get-TWTweakStatus $r.Tag $st } }

function Invoke-TweakRows([bool]$Apply) {
    $rows = @(Get-Checked $script:TweakRows)
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn tinh chỉnh.'); return }
    $verb = if ($Apply) { 'Áp dụng' } else { 'Hoàn tác' }
    $note = ''
    if (-not $Apply) {
        # Muc LAWindows chua tung ap dung thi khong co gi de hoan tac (tranh ghi de cai dat rieng cua nguoi dung / cong ty)
        $rows = @($rows | Where-Object { (Get-TWTweakStatus $_.Tag) -eq 'Đã áp dụng' -or (Test-TWTweakHasState $_.Tag) })
        if (-not $rows) { [void](Show-Msg 'Các mục đã tick chưa được áp dụng nên không có gì để hoàn tác.'); return }
        if (@($rows | Where-Object { -not (Test-TWTweakHasState $_.Tag) }).Count) { $note = "`n`nMột số mục không phải do LAWindows bật nên sẽ về mặc định của Windows." }
    }
    if (-not (Confirm-Action ("$verb $($rows.Count) tinh chỉnh:`n" + (Format-List @($rows | ForEach-Object { $_.Name }) 15) + $note + "`n`nTiếp tục?"))) { return }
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
    $script:TabLoaded['TabPower'] = $false; $script:TabLoaded['TabSvc'] = $false   # hai trang nay hien lai cung cai dat
    Stop-Busy "$verb xong $($rows.Count - $fail)/$($rows.Count) tinh chỉnh"
    if ($fail) { [void](Show-Msg "$fail tinh chỉnh gặp lỗi – xem tab Nhật ký." 'OK' 'Warning') }
    if ($needExplorer -and (Confirm-Action 'Một số thay đổi cần khởi động lại File Explorer (thanh tác vụ sẽ nháy trong giây lát). Làm ngay?')) { Restart-TWExplorer }
    if ($needSignout) { [void](Show-Msg 'Một số thay đổi (hiệu ứng) có tác dụng sau khi đăng xuất và đăng nhập lại.') }
}
$ui.TweakRecBtn.Add_Click({ foreach ($r in (Get-VisibleTweaks)) { $r.Selected = [bool]$r.Tag.recommended -and $r.Status -ne 'Đã áp dụng' } })
$ui.TweakLowBtn.Add_Click({ foreach ($r in (Get-VisibleTweaks)) { $r.Selected = [bool]$r.Tag.lowend -and $r.Status -ne 'Đã áp dụng' } })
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
    Stop-Busy $(if ($script:TWCancel) { 'Đã dừng – kết quả chưa đầy đủ' } else { "Tổng: $(Format-TWSize $total) trong $path" })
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
function Add-MaintCard([string]$Title, [string]$Desc, [object[]]$Buttons, $Panel = $ui.FixPanel) {
    $card = New-Object System.Windows.Controls.Border; $card.Style = $window.FindResource('Card')
    $sp = New-Object System.Windows.Controls.StackPanel
    $t = New-Object System.Windows.Controls.TextBlock; $t.Text = TT $Title; $t.FontWeight = 'SemiBold'; $t.FontSize = 14; $t.Foreground = (TWC '#F3F4F6'); $t.TextWrapping = 'Wrap'
    $d = New-Object System.Windows.Controls.TextBlock; $d.Text = TT $Desc; $d.Style = $window.FindResource('Hint'); $d.Margin = '0,6,0,12'
    $bp = New-Object System.Windows.Controls.WrapPanel
    foreach ($b in $Buttons) {
        $btn = New-Object System.Windows.Controls.Button; $btn.Content = TT $b[0]; $btn.Margin = '0,0,8,4'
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
) $ui.BackupPanel
Add-MaintCard 'Dọn kho thành phần WinSxS' 'Xóa các bản cập nhật Windows cũ đã bị thay thế (DISM StartComponentCleanup). An toàn, có thể giải phóng vài GB. Sau đó không gỡ được các bản cập nhật cũ.' @(
    , @('Dọn WinSxS', { if (Confirm-Action 'Dọn WinSxS mất 5–15 phút và không gỡ được các bản cập nhật cũ sau đó. Tiếp tục?') { Start-TWConsole 'LAWindows - WinSxS' 'DISM /Online /Cleanup-Image /AnalyzeComponentStore & DISM /Online /Cleanup-Image /StartComponentCleanup' } })
) $ui.DeepPanel
Add-MaintCard 'Windows.old và file cài đặt cũ' 'Dùng Disk Cleanup của Windows để xóa bản Windows cũ sau khi nâng cấp (có thể tới 20 GB). Chọn "Clean up system files".' @(
    , @('Mở Disk Cleanup', { Start-Process cleanmgr.exe "/d $env:SystemDrive" })
) $ui.DeepPanel

# ================= Cai phan mem =================
$script:InstRows = New-Collection
$script:InstCat = 'Tất cả'
$script:InstView = [System.Windows.Data.CollectionViewSource]::GetDefaultView($script:InstRows)
$script:InstView.Filter = [Predicate[object]] {
    param($row)
    if ($script:InstCat -ne 'Tất cả' -and $row.Group -ne $script:InstCat) { return $false }
    $q = $ui.InstSearch.Text
    if ([string]::IsNullOrWhiteSpace($q)) { return $true }
    $q = [Management.Automation.WildcardPattern]::Escape($q)
    return ($row.Name -like "*$q*" -or $row.Group -like "*$q*" -or $row.Description -like "*$q*" -or (TT $row.Group) -like "*$q*" -or (TT $row.Description) -like "*$q*")
}
$ui.InstGrid.ItemsSource = $script:InstView
$ui.InstSearch.Add_TextChanged({ $script:InstView.Refresh() })
function Update-InstSel {
    $n = @(Get-Checked $script:InstRows).Count
    $ui.InstSelInfo.Text = TT $(if ($n) { "Đã chọn: $n" } else { '' })
    $ui.InstRunBtn.Content = TT $("Cài đặt ($n)")
}
$script:InstCats = [ordered]@{ 'Tất cả' = 0 }
foreach ($e in (Get-TWAppCatalog)) {
    $r = New-Row; $r.Name = $e.name; $r.Group = $e.category; $r.Description = $e.desc; $r.Tag = $e; $r.Status = ''
    $r.add_PropertyChanged({ param($s, $e) if ($e.PropertyName -eq 'Selected') { Update-InstSel } })
    $script:InstRows.Add($r)
    $script:InstCats['Tất cả']++
    $script:InstCats[[string]$e.category] = 1 + [int]$script:InstCats[[string]$e.category]
}
foreach ($k in $script:InstCats.Keys) {
    [void]$ui.InstCats.Children.Add((New-TWChip "$k ($($script:InstCats[$k]))" 'instcat' $k ($k -eq 'Tất cả') { param($s, $e) $script:InstCat = [string]$s.Tag; $script:InstView.Refresh() }))
}
function Update-InstInfo { $ui.InstInfo.Text = TT $(if (Get-TWWingetPath) { "Cài bằng winget, chế độ im lặng – $($script:InstRows.Count) phần mềm" } else { Get-TWWingetProblem }) }
# Chua co winget (Windows 10 cu, LTSC, may khong co Store): hoi roi tu cai tu GitHub cua Microsoft. Tra ve $true neu dung duoc winget.
function Confirm-TWWinget([switch]$NoAsk) {
    if (Get-TWWingetPath -Refresh) { return $true }
    $why = Get-TWWingetProblem
    if ([Environment]::OSVersion.Version.Build -lt 17763) { [void](Show-Msg $why 'OK' 'Warning'); return $false }
    if (-not $NoAsk -and -not (Confirm-Action "$why`n`nLAWindows cài winget từ bản phát hành chính thức của Microsoft trên GitHub (không cần Microsoft Store), kiểm tra mã SHA-256 trước khi cài. Tải khoảng 320 MB. Tiếp tục?")) { return $false }
    Start-Busy 'Đang cài winget…'
    try { [void](Install-TWWinget); Stop-Busy 'Đã cài winget'; Update-InstInfo; return $true }
    catch { Stop-Busy 'Không cài được winget'; Write-TWLog "Cài winget: $($_.Exception.Message)" 'ERROR'; [void](Show-Msg "Không cài được winget:`n$($_.Exception.Message)" 'OK' 'Warning'); Update-InstInfo; return $false }
}

function Update-InstallRows {
    foreach ($r in $script:InstRows) {
        if ($r.Status -like 'Đang*') { continue }
        $r.Status = if (Test-TWCatalogInstalled $r.Tag $script:AllApps) { 'Đã cài' } else { 'Chưa cài' }
    }
}
# Cai phan mem: dung winget neu co; Windows 10 cu (truoc 1809) hoac khi khong muon cai winget thi tai bo cai goc
# tu link trong kho winget (kiem tra SHA-256). Thanh phan bo tro con thieu (Visual C++, WebView2, .NET) duoc cai truoc.
function Install-InstRows($Rows, [switch]$Force) {
    $useWinget = [bool](Get-TWWingetPath -Refresh)
    if (-not $useWinget -and [Environment]::OSVersion.Version.Build -ge 17763) {
        $a = Show-Msg ("$(Get-TWWingetProblem)`n`nCó: cài winget trước (tải khoảng 320 MB một lần; sau đó cài và cập nhật phần mềm hàng loạt nhanh hơn).`nKhông: cài trực tiếp từng phần mềm từ bộ cài gốc.") 'YesNoCancel' 'Question'
        if ([string]$a -eq 'Cancel') { return }
        if ([string]$a -eq 'Yes') { $useWinget = Confirm-TWWinget -NoAsk }
    }
    if (-not $useWinget -and (Test-NeedAdmin)) { return }
    $miss = @()
    if (Test-TWAdmin) { try { $miss = @(Get-TWPrereqStatus | Where-Object { $_.Group -eq 'Cần thiết' -and $_.State -in 'Thiếu', 'Cũ' -and $_.Key -ne 'winget' }) } catch {} }
    $verb = if ($Force) { 'Cài lại' } else { 'Cài' }
    $how = if ($useWinget) { 'bằng winget' } else { 'từ bộ cài gốc (tải trực tiếp, kiểm tra mã SHA-256)' }
    $msg = "$verb $(@($Rows).Count) phần mềm $how, chế độ im lặng:`n" + (Format-List @($Rows | ForEach-Object { $_.Name }) 15)
    if ($miss) { $msg += "`n`nCài thêm thành phần Windows còn thiếu (nhiều phần mềm cần):`n" + (Format-List @($miss | ForEach-Object { $_.Name }) 10) }
    $msg += "`n`nLAWindows sẽ đồng ý điều khoản cấp phép của từng gói thay bạn. Tiếp tục?"
    if (-not (Confirm-Action $msg)) { return }
    Start-Busy "Đang $($verb.ToLower()) phần mềm…"
    $script:PrqNeedReboot = $false
    if ($miss) { [void](Install-TWPrereqList $miss) }
    $ok = 0; $i = 0; $n = @($Rows).Count
    foreach ($r in $Rows) {
        $i++
        if ($script:TWCancel) { break }
        Set-TWProgress "Đang cài ($i/$n): $($r.Name) – tải về có thể mất vài phút" ($i / $n * 100)
        $r.Status = 'Đang cài…'
        $res = if ($useWinget) { Install-TWWingetPackage -Id $r.Tag.id -Force:$Force } else { Install-TWDirectPackage $r.Tag.id $r.Name }
        $r.Status = if ($res.Success) { 'Đã cài' } else { $res.Message }
        if ($res.Success) { $ok++; $r.Selected = $false }
    }
    if ($ok) { $script:TabLoaded['TabApps'] = $false; $script:TabLoaded['TabStartup'] = $false }   # danh sach Go ung dung / Khoi dong doc lai khi mo
    Stop-Busy "Đã cài $ok/$n phần mềm"
    [void](Show-Msg ("Đã cài xong $ok/$n phần mềm. Xem cột Trạng thái và trang Nhật ký để biết chi tiết." + $(if ($script:PrqNeedReboot) { "`n`nMột số thành phần Windows cần khởi động lại máy." } else { '' })))
}
$ui.InstNoneBtn.Add_Click({ foreach ($r in $script:InstRows) { $r.Selected = $false } })
$ui.InstRefreshBtn.Add_Click({ Invoke-UI { Update-AppList } })
$ui.InstRunBtn.Add_Click({ Invoke-UI {
    $rows = @(Get-Checked $script:InstRows)
    if (-not $rows) { [void](Show-Msg 'Hãy tick chọn phần mềm cần cài.'); return }
    $already = @($rows | Where-Object { $_.Status -eq 'Đã cài' })
    $rows = @($rows | Where-Object { $_.Status -ne 'Đã cài' })
    if (-not $rows) { [void](Show-Msg 'Các phần mềm đã chọn đều đã có trên máy. Muốn cài lại, bấm nút "Cài lại" ở từng dòng.'); return }
    if ($already) { foreach ($r in $already) { $r.Selected = $false } }
    Install-InstRows $rows
} })
# Nut Cai / Cai lai o tung dong
$ui.InstGrid.AddHandler([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent, [System.Windows.RoutedEventHandler] {
    param($s, $e)
    $b = $e.OriginalSource
    if (-not ($b -is [System.Windows.Controls.Button]) -or -not ($b.Tag -is [LAWindows.TWRow])) { return }
    $e.Handled = $true
    $row = $b.Tag
    Invoke-UI { Install-InstRows @($row) -Force:($row.Status -eq 'Đã cài') }
})

# ================= File trung & file lon =================
$script:DupRows = New-Collection
$ui.DupGrid.ItemsSource = $script:DupRows
$ui.DupPath.Text = $env:USERPROFILE
$script:DupAutoText = 'Tự chọn bản thừa (giữ bản cũ nhất)'
$ui.DupModeLarge.Add_Checked({ $ui.DupMinMB.Text = '100'; $ui.DupAutoBtn.IsEnabled = $false; $ui.DupAutoBtn.Content = TT $($script:DupAutoText) })
$ui.DupModeDup.Add_Checked({ $ui.DupMinMB.Text = '1'; $ui.DupAutoBtn.IsEnabled = $true; $ui.DupAutoBtn.Content = TT $($script:DupAutoText) })
$ui.DupModeProj.Add_Checked({ $ui.DupMinMB.Text = '10'; $ui.DupAutoBtn.IsEnabled = $true; $ui.DupAutoBtn.Content = TT $("Tự chọn dự án ≥ $($script:TWStaleProjectDays) ngày không sửa") })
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
    $script:DupRows.Clear(); $ui.DupSummary.Text = TT $('')
    if ($ui.DupModeDup.IsChecked) {
        Start-Busy "Đang tìm file trùng trong $root…"
        $groups = Find-TWDuplicates -Roots @($root) -MinBytes $min -SkipPaths $skip
        $gi = 0; $waste = [long]0; $extra = 0
        foreach ($g in $groups) {
            $gi++
            $waste += $g.Size * ($g.Files.Count - 1); $extra += $g.Files.Count - 1
            foreach ($f in $g.Files) {
                $r = New-Row; $r.Group = "#$gi"; $r.Tag2 = $gi; $r.Name = $f.Name; $r.Path = $f.DirectoryName; $r.Size = $f.Length; $r.HasSize = $true
                $r.Extra = $f.LastWriteTime.ToString('dd/MM/yyyy HH:mm'); $r.SortKey = $f.LastWriteTime.Ticks; $r.Tag = $f
                $script:DupRows.Add($r)
            }
        }
        Select-DupExtras
        $ui.DupSummary.Text = TT $(if ($gi) { "$gi nhóm trùng, $extra bản thừa – có thể giải phóng $(Format-TWSize $waste)" } else { 'Không tìm thấy file trùng.' })
        Stop-Busy $(if ($script:TWCancel) { 'Đã dừng – kết quả chưa đầy đủ' } else { $ui.DupSummary.Text })
    } elseif ($ui.DupModeProj.IsChecked) {
        Start-Busy "Đang tìm dự án lập trình trong $root…"
        $hits = @(Find-TWProjectArtifacts -Root $root -SkipPaths $skip -MinBytes $min | ForEach-Object { $_ })
        $total = [long]0; $staleBytes = [long]0; $stale = 0
        foreach ($h in $hits) {
            $total += $h.Bytes; if ($h.Stale) { $stale++; $staleBytes += $h.Bytes }
            $r = New-Row; $r.Group = $h.Kind; $r.Name = $h.Name; $r.Path = $h.Project; $r.Size = $h.Bytes; $r.HasSize = $true
            $r.Extra = (Format-TWIdleDays $h.IdleDays) + $h.LastWriteTime.ToString(' (dd/MM/yyyy)'); $r.SortKey = $h.LastWriteTime.Ticks; $r.Tag = $h
            $r.Description = "$($h.Kind): $($h.FullName) – $('{0:N0}' -f $h.Files) file"
            $script:DupRows.Add($r)
        }
        Select-StaleProjects
        $ui.DupSummary.Text = TT $(if ($hits.Count) { "$($hits.Count) thư mục build ($(Format-TWSize $total)); $stale dự án ≥ $($script:TWStaleProjectDays) ngày không sửa – có thể giải phóng $(Format-TWSize $staleBytes)" } else { 'Không tìm thấy thư mục build nào.' })
        Stop-Busy $(if ($script:TWCancel) { 'Đã dừng – kết quả chưa đầy đủ' } else { $ui.DupSummary.Text })
    } else {
        Start-Busy "Đang tìm file lớn trong $root…"
        $files = Find-TWLargeFiles -Roots @($root) -MinBytes $min -SkipPaths $skip
        $total = [long]0; $n = 0
        foreach ($f in $files) {
            $n++; $total += $f.Length
            $r = New-Row; $r.Group = "$n"; $r.Name = $f.Name; $r.Path = $f.DirectoryName; $r.Size = $f.Length; $r.HasSize = $true
            $r.Extra = $f.LastWriteTime.ToString('dd/MM/yyyy HH:mm'); $r.SortKey = $f.LastWriteTime.Ticks; $r.Tag = $f
            $script:DupRows.Add($r)
        }
        $ui.DupSummary.Text = TT $(if ($n) { "$n file lớn, tổng $(Format-TWSize $total)" } else { 'Không có file nào vượt ngưỡng.' })
        Stop-Busy $(if ($script:TWCancel) { 'Đã dừng – kết quả chưa đầy đủ' } else { $ui.DupSummary.Text })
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
    $ui.ScheduleInfo.Text = TT $(if ($s) {
        $next = if ($s.NextRun) { ([datetime]$s.NextRun).ToString('dd/MM/yyyy HH:mm') } else { '—' }
        (TT "⏰ Dọn tự động: $(Format-ScheduleText $s) • $($s.Clean.Count) mục • lần chạy tới: $next") + $(if ($s.LastRun) { ' • ' + (TT $(if ($s.LastResult -in 0, 267009) { "lần trước: $($s.LastRun.ToString('dd/MM/yyyy HH:mm'))" } else { "lần trước bị lỗi: $($s.LastRun.ToString('dd/MM/yyyy HH:mm'))" })) })
    } else { '⏰ Chưa đặt lịch dọn rác tự động.' })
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
        if ($cur.At) { $c.SchTime.Text = TT $($cur.At) }
        $c.SchStatus.Text = TT $("Đang có lịch: $(Format-ScheduleText $cur) – $($cur.Clean.Count) mục. Lưu lại sẽ thay bằng lựa chọn bên dưới.")
    } else { $c.SchStatus.Text = TT $('Chưa có lịch. Chọn thời gian rồi bấm Lưu lịch.'); $c.SchRunNow.IsEnabled = $false; $c.SchDelete.IsEnabled = $false }
    $c.SchFreq.Add_SelectionChanged({ $c.SchDay.IsEnabled = ($c.SchFreq.SelectedIndex -ne 0) })
    $c.SchDay.IsEnabled = ($c.SchFreq.SelectedIndex -ne 0)
    $checked = @(Get-Checked $script:CleanerRows)
    $c.SchItems.Text = TT $("Sẽ dọn $($checked.Count) mục đang tick: " + (($checked | ForEach-Object { $_.Name }) -join '; '))
    if (-not $checked) { $c.SchItems.Text = TT $('Chưa tick mục nào ở tab Dọn rác.'); $c.SchSave.IsEnabled = $false }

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
    $apps = @(Get-Checked $script:AppRows)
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
    if (-not (Get-TWWingetPath) -and [Environment]::OSVersion.Version.Build -lt 17763) {
        $ui.UpdInfo.Text = TT $('Windows này không dùng được winget nên không quét bản mới hàng loạt được. Để lên bản mới: vào Thư viện phần mềm, bấm "Cài lại" ở phần mềm cần cập nhật.'); return
    }
    if (-not (Get-TWWingetPath)) { $ui.UpdInfo.Text = TT $((Get-TWWingetProblem) + ' Bấm Kiểm tra lại để cài winget.'); if ($script:UpdAskWinget) { if (-not (Confirm-TWWinget)) { return } } else { $script:UpdAskWinget = $true; return } }
    Start-Busy 'Đang kiểm tra bản cập nhật…'
    $list = @(Get-TWWingetUpgrades)
    if ($script:TWCancel) { $ui.UpdInfo.Text = TT 'Đã dừng – kết quả chưa đầy đủ'; Stop-Busy 'Đã dừng'; return }
    $script:UpdRows.Clear()
    foreach ($u in $list) {
        $r = New-Row; $r.Name = $u.Name; $r.Path = $u.Id; $r.Version = $u.Version; $r.Extra = $u.Available; $r.Tag = $u; $r.Status = 'Có bản mới'
        $script:UpdRows.Add($r)
    }
    $ui.UpdInfo.Text = TT $(if ($list.Count) { "$($list.Count) phần mềm có bản mới" } else { 'Mọi phần mềm đều đã là bản mới nhất.' })
    Stop-Busy $ui.UpdInfo.Text
}
$ui.UpdRefreshBtn.Add_Click({ Invoke-UI { Invoke-UpdScan } })
$ui.UpdAllBtn.Add_Click({ foreach ($r in $script:UpdRows) { $r.Selected = ($r.Status -eq 'Có bản mới') } })
$ui.UpdNoneBtn.Add_Click({ foreach ($r in $script:UpdRows) { $r.Selected = $false } })
$ui.UpdRunBtn.Add_Click({ Invoke-UI {
    $rows = @(Get-Checked $script:UpdRows)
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
    $items = @(Find-TWBrokenItems -InstalledApps $script:AllApps)
    $script:BrkRows.Clear()
    foreach ($it in $items) {
        $r = New-Row; $r.Group = $it.Type; $r.Name = $it.Name; $r.Extra = $it.Where; $r.Description = $it.Detail; $r.Path = $it.Path; $r.Tag = $it
        $r.Selected = ($it.Type -ne 'Mục gỡ cài đặt')
        $script:BrkRows.Add($r)
    }
    $ui.BrkSummary.Text = TT $(if ($items.Count) { "Tìm thấy $($items.Count) mục hỏng" } else { 'Không có lối tắt hay mục hỏng nào.' })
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
        if ($d.Date) { $r.SortKey = ([datetime]$d.Date).Ticks }
        $r.Extra = if ($d.Date) { ([datetime]$d.Date).ToString('dd/MM/yyyy') } else { '' }
        $r.Path = $d.Driver; $r.Status = $d.State; $r.Tag = $d; $r.Selected = $d.Old
        if ($d.PSObject.Properties['Size']) { $r.Size = $d.Size; $r.HasSize = $true }
        $script:DrvRows.Add($r)
    }
    $old = @($script:DrvAll | Where-Object { $_.Old }); $sum = [long]0; foreach ($d in $old) { $sum += $d.Size }
    $ui.DrvSummary.Text = TT $(if ($old.Count) { "$($old.Count) driver cũ, khoảng $(Format-TWSize $sum)" } else { 'Không có driver cũ cần dọn.' })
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
    $ui.SysAdvice.Text = TT $(if ($adv) { $adv -join "`n" } else { 'Máy đang ở trạng thái tốt. Hãy dọn rác định kỳ (có thể đặt lịch ở tab Dọn rác).' })
    $bad = @($script:SysItems | Where-Object { $_.Level -eq 'Cần xử lý' }).Count; $warn = @($script:SysItems | Where-Object { $_.Level -eq 'Nên xem' }).Count
    $ui.SysSummary.Text = TT $("$bad mục cần xử lý, $warn mục nên xem")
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
function Update-Home([switch]$Fast) {
    Start-Busy 'Đang kiểm tra máy…'
    $rows = @($script:CleanerRows | Where-Object { $_.Tag.default -and -not ($_.Tag.admin -and -not (Test-TWAdmin)) })
    $junk = if ($Fast) { [long]-1 } else { Invoke-CleanerScanRows $rows }
    if ($script:TWCancel) { Stop-Busy 'Đã dừng'; return }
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
    $ui.HomeScore.Text = TT $([string]$h.Score)
    $color = switch ($h.Level) { 'Tốt' { (TWC '#22C55E') } 'Khá' { (TWC '#F59E0B') } default { (TWC '#EF4444') } }
    $ui.HomeRing.Stroke = $color
    $ui.HomeLevel.Text = TT $("Máy đang ở mức: $($h.Level)")
    $todo = @($h.Items | Where-Object { $_.Level -in 'Cần xử lý', 'Nên xem' }).Count
    $ui.HomeSummary.Text = if ($todo) { (TT "$todo việc nên làm (bấm Xem chi tiết).") + $(if ($junk -ge 0) { ' ' + (TT "Có thể dọn khoảng $(Format-TWSize $junk) file rác.") } else { '' }) } else { TT 'Mọi thứ đều ổn. Hãy dọn rác định kỳ để máy luôn gọn.' }
    Stop-Busy
}
$ui.HomeRefreshBtn.Add_Click({ Invoke-UI { Update-Dash; Update-Home } })
$ui.HomeDetailBtn.Add_Click({ Show-TWPage 'TabHome' })
$ui.HomeGrid.AddHandler([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent, [System.Windows.RoutedEventHandler] {
    param($s, $e)
    $tab = [string]$e.OriginalSource.Tag
    if ($tab -and $ui[$tab]) { Show-TWPage $tab }
})
$ui.HomeOptimizeBtn.Add_Click({ Invoke-UI {
    $rows = @($script:CleanerRows | Where-Object { $_.Tag.default -and -not ($_.Tag.admin -and -not (Test-TWAdmin)) })
    $notScanned = @($rows | Where-Object { -not $_.Tag2 })
    if ($notScanned) { Start-Busy 'Đang quét rác…'; [void](Invoke-CleanerScanRows $notScanned); Stop-Busy; if ($script:TWCancel) { $ui.StatusText.Text = TT 'Đã dừng'; return } }
    $sum = [long]0; foreach ($r in $rows) { $sum += $r.Size }
    $msg = "Tối ưu 1 chạm sẽ:`n  • Dọn khoảng $(Format-TWSize $sum) file rác ($($rows.Count) mục được chọn sẵn ở tab Dọn rác; file tạm và bộ đệm bị xóa hẳn, không vào Thùng rác)`n  • Xóa bộ nhớ đệm DNS`n  • Thu gọn RAM nếu đang dùng từ 70 %`n`nTiếp tục?"
    if (-not (Confirm-Action $msg)) { return }
    Start-Busy 'Đang tối ưu…'
    $freed = [long]0; $i = 0
    foreach ($r in $rows) {
        $i++; if ($script:TWCancel) { break }
        Set-TWProgress "Đang dọn: $($r.Name)" ($i / [Math]::Max(1, $rows.Count) * 90)
        $res = Invoke-TWCleanerClean $r.Tag $r.Tag2
        $freed += $res.Freed
        $r.Status = if ($res.Skipped) { $res.Note } else { "Đã dọn $(Format-TWSize $res.Freed)" }
        $r.Tag2 = $null; $r.Size = [Math]::Max([long]0, [long]($r.Size - $res.Freed))
    }
    if ($script:TWCancel) {
        Write-TWLog "Tối ưu 1 chạm: đã dừng, dọn được $(Format-TWSize $freed)" 'WARN'
        Stop-Busy "Đã dừng – mới dọn được $(Format-TWSize $freed)"; return
    }
    Set-TWProgress 'Đang xóa bộ nhớ đệm DNS…'
    try { & ipconfig.exe /flushdns | Out-Null } catch {}
    # Con nhieu RAM thi khong thu gon: Windows se phai doc lai du lieu tu o dia, chuong trinh dang mo bi khung
    $load = [int](Get-TWMemoryStatus).Load
    if ($load -ge 70) {
        Set-TWProgress 'Đang thu gọn RAM…'
        $trim = Invoke-TWTrimMemory
        $ramText = "RAM trống thêm $(Format-TWSize $trim.Freed)"
    } else { $ramText = "RAM còn nhiều (đang dùng $load %), không cần thu gọn" }
    Write-TWLog "Tối ưu 1 chạm: dọn $(Format-TWSize $freed)" 'OK'
    Stop-Busy
    [void](Show-Msg ((TT "Đã tối ưu xong:`n  • Giải phóng $(Format-TWSize $freed) ổ đĩa") + "`n  • " + (TT $ramText) + "`n  • " + (TT 'Đã xóa bộ nhớ đệm DNS')))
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
        if ($Quiet) { $script:TWCancel = $false }   # co the con tu lan bam Dung truoc
        $job = New-Object LAWindows.ProcSnapshotJob
        Wait-TWJob $job
        $snap = $job.Result.ToArray()
        if (-not $snap -or ($Quiet -and $script:Busy)) { return }
        $groups = ConvertTo-TWProcessGroups $snap
        $checked = @{}; foreach ($r in $script:ProcRows) { if ($r.Selected) { $checked[$r.Kind] = $true } }
        $sel = if ($ui.ProcGrid.SelectedItem) { $ui.ProcGrid.SelectedItem.Kind } else { $null }
        $script:ProcRows.Clear()
        foreach ($g in $groups) {
            $r = New-Row; $r.Name = $g.Description; $r.Kind = $g.Name; $r.Count = $g.Count; $r.Size = $g.Memory; $r.HasSize = $true
            $r.Version = ('{0:N1} %' -f $g.Cpu); $r.SortKey = $g.Cpu; $r.Path = $g.Path; $r.Tag = $g
            $r.Status = if ($g.Protected) { 'Hệ thống' } elseif ($g.Hung) { 'Không phản hồi' } else { '' }
            $r.Selected = [bool]$checked[$g.Name]
            $script:ProcRows.Add($r)
            if ($sel -and $g.Name -eq $sel) { $ui.ProcGrid.SelectedItem = $r }
        }
        $m = Get-TWMemoryStatus
        $ui.ProcRamBar.Value = $m.Load
        $ui.ProcRamBar.Foreground = if ($m.Load -ge 90) { (TWC '#EF4444') } elseif ($m.Load -ge 80) { (TWC '#F59E0B') } else { (TWC '#14B8A6') }
        $ui.ProcRamText.Text = TT $("RAM: đang dùng $(Format-TWSize $m.Used) / $(Format-TWSize $m.Total) ($($m.Load) %) – còn trống $(Format-TWSize $m.Available) · $($snap.Count) tiến trình")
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
    if ($ui.ProcAuto.IsChecked -and -not $script:Busy -and (Get-ActiveLeaf) -eq 'TabProc' -and $window.IsActive) {
        try { Update-ProcList -Quiet } catch {}
    }
})
$script:ProcTimer.Start()

# ================= Dich vu & nguon =================
$script:SvcRows = New-Collection
$ui.SvcGrid.ItemsSource = $script:SvcRows
function Update-PowerInfo {
    $plans = @(Get-TWPowerPlans)
    $ui.PwrCombo.Items.Clear()
    foreach ($p in $plans) {
        $it = New-Object System.Windows.Controls.ComboBoxItem; $it.Content = TT $($p.Name); $it.Tag = $p.Guid; $it.ToolTip = TT $($p.Guid)
        [void]$ui.PwrCombo.Items.Add($it)
        if ($p.Active) { $ui.PwrCombo.SelectedItem = $it }
    }
    $act = $plans | Where-Object Active | Select-Object -First 1
    $bat = Test-TWHasBattery
    $ui.PwrInfo.Text = (TT "Đang dùng: $(if ($act) { $act.Name } else { '?' }).") + ' ' + (TT $(if ($bat) { 'Máy có pin: chế độ hiệu năng cao làm hao pin và nóng hơn, chỉ nên dùng khi cắm sạc.' } else { 'Máy bàn: nên chọn High performance / Hiệu suất tối đa để CPU luôn sẵn sàng.' }))
}
function Update-WuInfo {
    $p = Get-TWUpdatePause
    $ui.WuInfo.Text = TT $(if ($p) { "Đang tạm dừng đến $($p.ToString('dd/MM/yyyy HH:mm')). Nhớ cho chạy lại để nhận bản vá bảo mật." } else { 'Windows Update đang chạy bình thường. Tạm dừng khi cần máy ổn định (thi, làm việc gấp) hoặc mạng yếu; tối đa 5 tuần.' })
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
    $ui.SvcSummary.Text = TT $("$($items.Count) dịch vụ, $off đã tắt")
    Update-WuInfo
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
    Set-TWPowerPlan ([string]$p.Tag); Update-PowerInfo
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
    Update-WuInfo
    [void](Show-Msg "Đã tạm dừng Windows Update đến $($until.ToString('dd/MM/yyyy')). Có thể cho chạy lại bất cứ lúc nào.")
} })
$ui.WuResumeBtn.Add_Click({ Invoke-UI {
    if (-not (Test-TWAdmin)) { [void](Show-Msg 'Cần mở LAWindows bằng quyền Administrator.'); return }
    Resume-TWUpdates; Update-WuInfo
} })

# ================= Sua loi nhanh =================
foreach ($fx in (Get-TWQuickFixes)) {
    if ($fx.Id -in 'print', 'net') { continue }   # print: o May in > Tien ich; net: o the 'Mat mang' cua tab Mang
    $desc = (TT $fx.Desc) + $(if ($fx.Admin) { ' ' + (TT '(Cần quyền Administrator.)') } else { '' }) + $(if ($fx.Reboot) { ' ' + (TT 'Cần khởi động lại máy sau khi sửa.') } else { '' })
    $act = [scriptblock]::Create("Invoke-QuickFixCard '$($fx.Id)'")
    Add-MaintCard $fx.Name $desc @(, @('Sửa ngay', $act)) $ui.FixPanel
}
Add-MaintCard 'Sửa lỗi file hệ thống' 'Chạy DISM /RestoreHealth rồi SFC /scannow trong cửa sổ riêng. Mất 10–30 phút; nên chạy khi máy hay lỗi lặt vặt, màn hình xanh.' @(
    , @('Chạy kiểm tra & sửa', { if (Test-NeedAdmin) { return }; Start-TWConsole 'LAWindows - DISM & SFC' 'DISM /Online /Cleanup-Image /RestoreHealth & sfc /scannow' })
) $ui.FixPanel
Add-MaintCard 'Thanh tác vụ, File Explorer bị treo' 'Khởi động lại File Explorer và thanh tác vụ khi bị treo hoặc sau khi tinh chỉnh giao diện.' @(
    , @('Khởi động lại Explorer', { Restart-TWExplorer })
) $ui.FixPanel
Add-MaintCard 'Kiểm tra lỗi ổ đĩa' 'Quét lỗi hệ thống file của ổ C: khi máy đang chạy (chkdsk /scan, không cần khởi động lại). Nếu có lỗi, Windows sẽ hẹn sửa ở lần khởi động sau.' @(
    , @('Quét ổ C:', { if (Test-NeedAdmin) { return }; Start-TWConsole 'LAWindows - CHKDSK' "chkdsk $env:SystemDrive /scan" })
) $ui.FixPanel
Add-MaintCard 'Mất mạng, lỗi DNS, web không vào được' "Thử lần lượt từ nhẹ đến mạnh:`n1. Xóa cache DNS: web không vào được hoặc vào nhầm địa chỉ cũ.`n2. Làm mới IP: trùng IP hoặc nhận IP 169.254.x.x, mạng ngắt vài giây.`n3. Đặt lại mạng: đặt lại Winsock và TCP/IP, giữ nguyên IP tĩnh; cần quyền Administrator và khởi động lại máy." @(
    @('1. Xóa cache DNS', { $o = (& ipconfig.exe /flushdns) -join ' '; Write-TWLog "ipconfig /flushdns: $o" 'OK'; [void](Show-Msg 'Đã xóa bộ nhớ đệm DNS.') }),
    @('2. Làm mới IP', {
        if (-not (Confirm-Action 'Mạng sẽ ngắt vài giây trong lúc xin lại địa chỉ IP. Tiếp tục?')) { return }
        Start-Busy 'Đang làm mới IP…'
        $o = @(Invoke-TWBackground -Script { try { (& ipconfig.exe /release) | Out-Null } finally { (& ipconfig.exe /renew) -join "`n" } } -Status 'Đang xin lại địa chỉ IP…')
        Write-TWLog 'Đã làm mới địa chỉ IP (ipconfig /release, /renew)' 'OK'
        Stop-Busy 'Đã làm mới IP'
        if ((Get-ActiveLeaf) -eq 'TabNet') { Update-NetTab }
    }),
    @('3. Đặt lại mạng', { Invoke-QuickFixCard 'net' })
) $ui.NetFixPanel
Add-MaintCard 'Cài đặt mạng của Windows' 'Mở nhanh danh sách card mạng (bật/tắt, đổi IP tĩnh) hoặc trang Cài đặt mạng (Đặt lại mạng nằm ở cuối trang Nâng cao).' @(
    @('Network Connections', { Start-Process ncpa.cpl }),
    @('Cài đặt mạng', { Start-Process 'ms-settings:network-advancedsettings' })
) $ui.NetFixPanel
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

# ================= Dashboard: cau hinh may + CPU / RAM / GPU truc tiep =================
$script:DashInfo = $null
function Get-UsageBrush([double]$Pct) { if ($Pct -ge 90) { (TWC '#EF4444') } elseif ($Pct -ge 75) { (TWC '#F59E0B') } else { (TWC '#14B8A6') } }
function Set-DashBar($Bar, [double]$Pct) { $Bar.Value = $Pct; $Bar.Foreground = Get-UsageBrush $Pct }
function New-TB([string]$Text, [double]$Size = 13, [string]$Color = '', [string]$Weight = 'Normal') {
    $t = New-Object System.Windows.Controls.TextBlock
    $t.Text = TT $Text; $t.FontSize = $Size; $t.FontWeight = $Weight; $t.TextTrimming = 'CharacterEllipsis'
    if ($Color) { $t.Foreground = $Color }
    return $t
}
function Format-TWUptime($Boot) {
    if (-not $Boot) { return '–' }
    $u = (Get-Date) - $Boot
    if ($u.TotalDays -ge 1) { return ('{0} ngày {1} giờ' -f [int][Math]::Floor($u.TotalDays), $u.Hours) }
    return ('{0} giờ {1} phút' -f $u.Hours, $u.Minutes)
}
# Tinh tu lan bat may / thuc day gan nhat (Fast Startup: Tat may roi bat lai khong doi LastBootUpTime)
function Update-DashUptime {
    $d = $script:DashInfo
    $on = if ($d.Wake -and $d.Wake -gt $d.Boot) { $d.Wake } else { $d.Boot }
    $ui.DashUptime.Text = TT $(Format-TWUptime $on)
    $tip = if ($on) { "Bật / mở lại lúc $($on.ToString('HH:mm dd/MM/yyyy'))" } else { '' }
    if ($d.Boot -and $on -ne $d.Boot) {
        $tip += "`nKhởi động lại (Restart) gần nhất: $($d.Boot.ToString('HH:mm dd/MM/yyyy'))"
        if ($d.FastStartup) { $tip += "`nMáy bật Fast Startup: Tắt máy rồi bật lại không làm mới Windows như Restart." }
    }
    $ui.DashUptime.ToolTip = TT $($tip)
}
function Get-TWOrDash($v) { $t = "$v".Trim(); if ($t) { $t } else { '–' } }

# Mo trang: hien ngay ban luu lan truoc (neu co), roi doc lai o nen va cap nhat
function Update-Dash {
    if (-not $script:DashInfo) { $c = Read-TWDashCache; if ($c) { $script:DashInfo = $c; try { Show-DashInfo $c } catch {} } }
    Start-Busy 'Đang đọc cấu hình máy…'
    $d = Get-TWDashboardInfo
    if (-not $d) { Stop-Busy; return }
    $script:DashInfo = $d
    foreach ($k in @($d.Disks)) {
        if ($k.Media -notin 'SSD', 'HDD') { continue }
        foreach ($v in @($k.Volumes)) { if ($v.Letter) { $script:TWSsdCache[([string]$v.Letter).Substring(0, 1).ToUpperInvariant()] = ($k.Media -eq 'SSD') } }
    }
    Show-DashInfo $d
    Save-TWDashCache $d
    Stop-Busy
}
function Show-DashInfo($d) {
    $ui.DashPcName.Text = TT $(Get-TWOrDash $d.PcName)
    $ui.DashMaker.Text = TT $(Get-TWOrDash $d.Maker)
    $ui.DashModel.Text = TT $(Get-TWOrDash $d.Model)
    $ui.DashBoard.Text = TT $(Get-TWOrDash $d.Board)
    $ui.DashSerial.Text = TT $(Get-TWOrDash $d.Serial)
    $ui.DashBios.Text = TT $(Get-TWOrDash $d.Bios)
    foreach ($n in 'DashModel', 'DashBoard', 'DashSerial', 'DashPcName') { $ui[$n].ToolTip = $ui[$n].Text }

    $ui.DashCpuName.Text = TT $(Get-TWOrDash $d.CpuName); $ui.DashCpuName.ToolTip = TT $($d.CpuName)
    $ui.DashCpuDetail.Text = TT $("$($d.Cores) nhân · $($d.Threads) luồng")
    $ram = if ($d.RamInstalled -gt 0) { $d.RamInstalled } else { $d.RamTotal }
    $ui.DashRamName.Text = TT $((@((Format-TWSize $ram), $d.RamType, $(if ($d.RamSpeed) { "$($d.RamSpeed) MHz" }), $(if ($d.RamSticks) { TT "$($d.RamSticks) thanh nhớ" })) | Where-Object { $_ }) -join ' · ')
    $g = @($d.Gpus)
    if ($g) {
        $ui.DashGpuName.Text = TT $($g[0].Name + $(if ($g.Count -gt 1) { " (+$($g.Count - 1))" } else { '' }))
        $ui.DashGpuName.ToolTip = TT $((@($g | ForEach-Object { "$($_.Name) – VRAM $(Format-TWSize $_.Vram) – driver $($_.Driver)" }) -join "`n"))
        if (-not $script:GpuOk) { $ui.DashGpuDetail.Text = TT $("VRAM $(Format-TWSize $g[0].Vram)") }
    }

    $ui.DashOsName.Text = TT $(Get-TWOrDash $d.OsName)
    $ui.DashOsVer.Text = TT $("$($d.OsVersion) (build $($d.OsBuild))")
    $ui.DashOsInstall.Text = TT $(if ($d.InstallDate) { $d.InstallDate.ToString('dd/MM/yyyy') } else { '–' })
    Update-DashUptime
    $ui.DashOsArch.Text = TT $(Get-TWOrDash $d.OsArch)
    $ui.DashUser.Text = TT $(Get-TWOrDash $d.User)

    # Mang
    $ui.DashNetPanel.Children.Clear()
    foreach ($n in @($d.Nets)) {
        $b = New-Object System.Windows.Controls.Border; $b.BorderBrush = (TWC '#232832'); $b.BorderThickness = '0,0,0,1'; $b.Padding = '0,7,0,9'
        $sp = New-Object System.Windows.Controls.StackPanel
        $top = New-Object System.Windows.Controls.DockPanel
        $badge = New-Object System.Windows.Controls.Border; $badge.CornerRadius = 9; $badge.Padding = '8,1'; $badge.VerticalAlignment = 'Center'; $badge.Margin = '8,0,0,0'
        $badge.Background = if ($n.Up) { (TWC '#134E4A') } else { (TWC '#3B1F24') }
        $badge.Child = New-TB $(if ($n.Up) { 'Kết nối' } else { 'Ngắt' }) 11.5 $(if ($n.Up) { (TWC '#5EEAD4') } else { (TWC '#FCA5A5') })
        [System.Windows.Controls.DockPanel]::SetDock($badge, 'Right'); [void]$top.Children.Add($badge)
        [void]$top.Children.Add((New-TB $n.Name 13 (TWC '#F3F4F6') 'SemiBold'))
        [void]$sp.Children.Add($top)
        $desc = New-TB $n.Desc 11.5 (TWC '#6B7280'); $desc.Margin = '0,2,0,0'; $desc.ToolTip = TT $("$($n.Desc)`nMAC: $($n.Mac)"); [void]$sp.Children.Add($desc)
        if ($n.Ip) { $ip = New-TB ("IP: $($n.Ip)" + $(if ($n.Up -and $n.Speed) { "  ·  $($n.Speed)" } else { '' })) 12 (TWC '#C4CAD3'); $ip.Margin = '0,3,0,0'; [void]$sp.Children.Add($ip) }
        $b.Child = $sp
        [void]$ui.DashNetPanel.Children.Add($b)
    }
    if (-not $d.Nets) { [void]$ui.DashNetPanel.Children.Add((New-TB 'Không đọc được thông tin card mạng.' 12 (TWC '#8B95A3'))) }

    # O cung
    $ui.DashDiskPanel.Children.Clear()
    foreach ($k in @($d.Disks)) {
        $b = New-Object System.Windows.Controls.Border; $b.Background = (TWC '#161A21'); $b.BorderBrush = (TWC '#232832'); $b.BorderThickness = 1; $b.CornerRadius = 8; $b.Padding = '14,12'; $b.Margin = '0,0,12,12'
        $sp = New-Object System.Windows.Controls.StackPanel
        $head = New-Object System.Windows.Controls.DockPanel
        $meta = New-TB ((@((Format-TWSize $k.Size), $k.Media, $k.Bus) | Where-Object { $_ -and $_ -ne 'Unspecified' }) -join ' · ') 12 (TWC '#8B95A3')
        [System.Windows.Controls.DockPanel]::SetDock($meta, 'Right'); $meta.Margin = '10,0,0,0'; [void]$head.Children.Add($meta)
        [void]$head.Children.Add((New-TB $(if ($k.Number -ge 0) { "Disk $($k.Number): $($k.Name)" } else { $k.Name }) 13 (TWC '#F3F4F6') 'SemiBold'))
        $head.Margin = '0,0,0,8'
        [void]$sp.Children.Add($head)
        foreach ($v in @($k.Volumes)) {
            $used = if ($v.Size -gt 0) { 100.0 * ($v.Size - $v.Free) / $v.Size } else { 0 }
            $row = New-Object System.Windows.Controls.DockPanel; $row.Margin = '0,4,0,0'
            $free = New-TB ('Trống {0:N0}% ({1} / {2})' -f (100 - $used), (Format-TWSize $v.Free), (Format-TWSize $v.Size)) 12 (TWC '#8B95A3')
            [System.Windows.Controls.DockPanel]::SetDock($free, 'Right'); [void]$row.Children.Add($free)
            [void]$row.Children.Add((New-TB ("$($v.Letter)  $($v.Label)".Trim()) 12.5 (TWC '#E5E7EB')))
            [void]$sp.Children.Add($row)
            $bar = New-Object System.Windows.Controls.ProgressBar; $bar.Height = 6; $bar.Maximum = 100; $bar.Margin = '0,6,0,4'
            Set-DashBar $bar $used
            [void]$sp.Children.Add($bar)
        }
        if (-not $k.Volumes) { [void]$sp.Children.Add((New-TB 'Không có phân vùng mang ký tự ổ.' 12 (TWC '#6B7280'))) }
        $b.Child = $sp
        [void]$ui.DashDiskPanel.Children.Add($b)
    }
    Update-DashLive
}

# Cap nhat CPU / RAM moi 2 giay, GPU moi 4 giay (doc o runspace rieng, khong chan giao dien)
$script:GpuJob = $null; $script:GpuOk = $false; $script:GpuFail = 0; $script:DashTick = 0
function Update-DashLive {
    $c = Get-TWCpuLoad
    if ($c -ge 0) { Set-DashBar $ui.DashCpuBar $c; $ui.DashCpuPct.Text = TT $(('{0:N0}%' -f $c)) }
    $m = Get-TWMemoryStatus
    Set-DashBar $ui.DashRamBar $m.Load; $ui.DashRamPct.Text = TT $("$($m.Load)%")
    $ui.DashRamDetail.Text = TT $("$(Format-TWSize $m.Used) / $(Format-TWSize $m.Total)")
    if ($script:DashInfo) { Update-DashUptime }
    $j = $script:GpuJob
    if ($j -and $j.Handle.IsCompleted) {
        $r = $null
        try { $r = @($j.PS.EndInvoke($j.Handle))[0]; $j.PS.Streams.ClearStreams() } catch { $j.PS.Dispose(); $script:GpuPS = $null }
        $script:GpuJob = $null
        if ($r -and $r.Util -ge 0) {
            $script:GpuOk = $true
            Set-DashBar $ui.DashGpuBar $r.Util; $ui.DashGpuPct.Text = ('{0:N0}%' -f $r.Util)
            # Card tich hop (Intel HD, AMD APU) gan nhu khong co VRAM rieng, dung chung RAM: hien so dung chung thay vi vai KB VRAM
            if ($r.Dedicated -ge 64MB -and $r.Dedicated -ge $r.Shared) { $ui.DashGpuDetail.Text = TT "Đang dùng $(Format-TWSize $r.Dedicated) VRAM" }
            elseif ($r.Shared -gt 0) { $ui.DashGpuDetail.Text = TT "Dùng chung $(Format-TWSize $r.Shared) RAM" }
            elseif ($r.Dedicated -gt 0) { $ui.DashGpuDetail.Text = TT "Đang dùng $(Format-TWSize $r.Dedicated) VRAM" }
        } elseif (-not $script:GpuOk) { $ui.DashGpuPct.Text = 'N/A'; $script:GpuFail++ }
    }
    $script:DashTick++
    $every = if (-not $window.IsActive) { 10 } elseif ($script:TWLite) { 5 } else { 2 }
    if (-not $script:GpuJob -and $script:GpuFail -lt 3 -and ($script:DashTick % $every -eq 1)) {
        # Dung lai mot runspace: tao moi moi lan rat ton CPU tren may yeu
        if (-not $script:GpuPS) { $script:GpuPS = [powershell]::Create(); [void]$script:GpuPS.AddScript($script:TWGpuCollector.ToString()) }
        $script:GpuJob = @{ PS = $script:GpuPS; Handle = $script:GpuPS.BeginInvoke() }
    }
}
$script:DashTimer = New-Object System.Windows.Threading.DispatcherTimer
$script:DashTimer.Interval = [TimeSpan]::FromSeconds(2)
$script:DashTimer.Add_Tick({ if ((Get-ActiveLeaf) -eq 'TabDash' -and $window.IsVisible -and $window.WindowState -ne 'Minimized' -and $script:TabLoaded['TabDash']) { try { Update-DashLive } catch {} } })

# Nut chep (Model / Bo mach / Serial) va Tim driver
$ui.DashPcCard.AddHandler([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent, [System.Windows.RoutedEventHandler] {
    param($s, $e)
    $b = $e.OriginalSource
    $n = [string]$b.Tag
    if (-not $n -or -not $ui[$n]) { return }
    $t = $ui[$n].Text
    if ($t -and $t -ne '–') { try { [System.Windows.Clipboard]::SetText($t); $ui.StatusText.Text = TT $("Đã chép: $t") } catch {} }
    $e.Handled = $true
})
function Open-DriverPage {
    $d = $script:DashInfo
    if (-not $d) { Update-Dash; $d = $script:DashInfo }
    if (-not $d) { return }
    $url = Get-TWDriverSupportUrl $d.Maker $d.Model $d.Serial
    if ($d.Serial) { try { [System.Windows.Clipboard]::SetText($d.Serial) } catch {} }
    Write-TWLog "Mở trang driver: $url"
    $ui.StatusText.Text = TT $('Đã chép số serial – dán vào trang hỗ trợ nếu được hỏi')
    Start-Process $url
}
$ui.DashDriverBtn.Add_Click({ Invoke-UI { Open-DriverPage } })

# ================= Thiet bi thieu / loi driver =================
$script:DevRows = New-Collection
$ui.DevGrid.ItemsSource = $script:DevRows
function Update-DevList {
    Start-Busy 'Đang kiểm tra thiết bị…'
    $list = @(Get-TWProblemDevices)
    if ($script:TWCancel) { Stop-Busy 'Đã dừng'; return }
    Show-DevRows $list
    Stop-Busy $ui.DevSummary.Text
}
function Show-DevRows([object[]]$List) {
    $script:DevRows.Clear()
    foreach ($d in $List) {
        $r = New-Row; $r.Name = $d.Name; $r.Group = $d.Kind; $r.Description = $d.Advice; $r.Path = $d.HardwareId; $r.Tag = $d
        $r.Status = (TT $d.State) + $(if ($d.Code) { ' ' + (TT "(mã $($d.Code))") } else { '' })
        $script:DevRows.Add($r)
    }
    $bad = @($List | Where-Object { $_.Rank -lt 3 }).Count; $off = $List.Count - $bad
    $ui.DevSummary.Text = TT $(if ($bad -and $off) { "$bad thiết bị cần xử lý, $off thiết bị đang tắt" } elseif ($bad) { "$bad thiết bị cần xử lý" } elseif ($off) { "Không có lỗi driver, $off thiết bị đang tắt" } else { 'Mọi thiết bị đều có driver và chạy bình thường.' })
    foreach ($b in 'DevCatalogBtn', 'DevCopyBtn', 'DevEnableBtn') { $ui[$b].IsEnabled = $false }
    if ($script:DevRows.Count) { $ui.DevGrid.SelectedIndex = 0 }
}
$ui.DevGrid.Add_SelectionChanged({
    $d = if ($ui.DevGrid.SelectedItem) { $ui.DevGrid.SelectedItem.Tag } else { $null }
    $ui.DevCopyBtn.IsEnabled = [bool]$d
    $ui.DevCatalogBtn.IsEnabled = [bool]($d -and (Get-TWDriverCatalogUrl $d.HardwareId))
    $ui.DevEnableBtn.IsEnabled = [bool]($d -and $d.CanEnable)
})
$ui.DevScanBtn.Add_Click({ Invoke-UI { Update-DevList } })
$ui.DevUpdateBtn.Add_Click({ Invoke-UI { Start-Process 'ms-settings:windowsupdate-optionalupdates' } })
$ui.DevMakerBtn.Add_Click({ Invoke-UI { Open-DriverPage } })
$ui.DevMgrBtn.Add_Click({ Invoke-UI { Start-Process 'mmc.exe' 'devmgmt.msc' } })
$ui.DevRescanBtn.Add_Click({ Invoke-UI {
    if (Test-NeedAdmin) { return }
    Start-Busy 'Đang dò lại phần cứng…'
    Invoke-TWDeviceRescan
    Update-DevList
} })
$ui.DevCatalogBtn.Add_Click({ Invoke-UI { if ($ui.DevGrid.SelectedItem) { Start-Process (Get-TWDriverCatalogUrl $ui.DevGrid.SelectedItem.Tag.HardwareId) } } })
$ui.DevCopyBtn.Add_Click({ Invoke-UI {
    if (-not $ui.DevGrid.SelectedItem) { return }
    $t = $ui.DevGrid.SelectedItem.Tag.HardwareId
    try { [System.Windows.Clipboard]::SetText($t); $ui.StatusText.Text = TT $("Đã chép: $t") } catch {}
} })
$ui.DevEnableBtn.Add_Click({ Invoke-UI {
    $row = $ui.DevGrid.SelectedItem
    if (-not $row -or (Test-NeedAdmin)) { return }
    if (-not (Confirm-Action "Bật lại thiết bị: $($row.Name)?")) { return }
    Start-Busy 'Đang bật thiết bị…'
    Enable-TWDevice $row.Tag.Id
    Update-DevList
} })

# ================= Toi uu tu dong (goi nhieu buoc) =================
$script:PresetRows = New-Collection
foreach ($p in (Get-TWPresets)) {
    $r = New-Row; $r.Name = $p.name; $r.Description = $p.desc; $r.Extra = "$(@($p.steps).Count) bước · $($p.time)"
    $r.Kind = [string][char][Convert]::ToInt32([string]$p.icon, 16); $r.Tag = $p
    $script:PresetRows.Add($r)
}
$ui.PresetList.ItemsSource = $script:PresetRows
$script:AutoStepRows = New-Collection
$ui.AutoSteps.ItemsSource = $script:AutoStepRows
function Show-Preset($Row) {
    $p = $Row.Tag
    $ui.AutoIcon.Text = TT $($Row.Kind); $ui.AutoTitle.Text = TT $($p.name); $ui.AutoDesc.Text = TT $($p.desc); $ui.AutoMeta.Text = TT $("Gồm $($Row.Extra)")
    $script:AutoStepRows.Clear()
    foreach ($st in @($p.steps)) {
        $r = New-Row; $r.Selected = $true; $r.Status = '○'; $r.Kind = (TWC '#6B7280'); $r.Name = $st.name; $r.Group = $st.cat; $r.Tag = $st
        $script:AutoStepRows.Add($r)
    }
    $ui.AutoSummary.Text = TT $('')
}
$ui.PresetList.Add_SelectionChanged({ if ($ui.PresetList.SelectedItem -and -not $script:Busy) { Show-Preset $ui.PresetList.SelectedItem } })
$ui.PresetList.SelectedIndex = 0
$ui.AutoRunBtn.Add_Click({ Invoke-UI {
    $p = $ui.PresetList.SelectedItem
    if (-not $p) { return }
    $steps = @($script:AutoStepRows | Where-Object { $_.Selected })
    if (-not $steps) { [void](Show-Msg 'Hãy tick ít nhất một bước.'); return }
    if (Test-NeedAdmin) { return }
    $msg = "Chạy gói '$($p.Name)' gồm $($steps.Count) bước:`n" + (Format-List @($steps | ForEach-Object { $_.Name }) 15)
    if ($steps | Where-Object { $_.Tag.type -eq 'bloat' }) { $msg += "`n`nBước gỡ ứng dụng cài sẵn sẽ gỡ các ứng dụng Store được gợi ý gỡ (xem danh sách ở Thư viện phần mềm → Gỡ ứng dụng)." }
    if ($steps | Where-Object { $_.Tag.type -eq 'clean' }) { $msg += "`nBước dọn rác xóa hẳn file tạm / bộ đệm (không vào Thùng rác)." }
    if (-not (Confirm-Action ($msg + "`n`nTiếp tục?"))) { return }
    foreach ($r in $script:AutoStepRows) { if ($r.Selected) { $r.Status = '○'; $r.Kind = (TWC '#6B7280') } else { $r.Status = '–'; $r.Kind = (TWC '#4B5563') }; $r.Group = $r.Tag.cat }
    Start-Busy "Đang chạy gói $($p.Name)…"
    if ($ui.AutoRestore.IsChecked) {
        Set-TWProgress 'Đang tạo điểm khôi phục (có thể mất 1 phút)…'
        if (-not (New-TWRestorePoint "LAWindows - trước gói $($p.Name)")) {
            if ((Show-Msg "Không tạo được điểm khôi phục (System Protection có thể đang tắt).`nCác tinh chỉnh vẫn hoàn tác được trong LAWindows. Tiếp tục?" 'YesNo' 'Warning') -ne 'Yes') { return }
        }
    }
    Write-TWLog "Tối ưu tự động: gói '$($p.Name)'"
    $ok = 0; $i = 0; $explorer = $false
    foreach ($r in $steps) {
        $i++
        if ($script:TWCancel) { $r.Status = '–'; continue }
        $r.Status = '◐'; $r.Kind = (TWC '#38BDF8')
        Set-TWProgress "Bước $i/$($steps.Count): $($r.Name)" ($i / $steps.Count * 100)
        try { $res = Invoke-TWPresetStep $r.Tag } catch { $res = New-TWStepResult $false $_.Exception.Message; Write-TWLog "$($r.Name): $($_.Exception.Message)" 'ERROR' }
        $r.Status = if ($res.Ok) { '✓' } else { '✗' }
        $r.Kind = if ($res.Ok) { (TWC '#4ADE80') } else { (TWC '#F87171') }
        $r.Group = $res.Note; $r.Extra = $res.Note
        Write-TWLog "  $($r.Name): $($res.Note)" $(if ($res.Ok) { 'OK' } else { 'WARN' })
        if ($res.Ok) { $ok++ }
        if ($res.NeedExplorer) { $explorer = $true }
    }
    $ui.AutoSummary.Text = TT $("Xong $ok/$($steps.Count) bước")
    Stop-Busy "Gói $($p.Name): xong $ok/$($steps.Count) bước"
    if ($script:TabLoaded['TabTweaks']) { Update-TweakStatus }
    $script:TabLoaded['TabSvc'] = $false; $script:TabLoaded['TabApps'] = $false; $script:TabLoaded['TabPower'] = $false
    if ($explorer -and (Confirm-Action 'Một số thay đổi giao diện cần khởi động lại File Explorer (thanh tác vụ sẽ nháy trong giây lát). Làm ngay?')) { Restart-TWExplorer }
} })

# ================= Mang =================
function Update-NetTab {
    Start-Busy 'Đang đọc cấu hình mạng…'
    $res = @(Invoke-TWBackground -Script { $script:TWDnsPresets = $args[0]; [pscustomobject]@{ Sum = (Get-TWNetSummary); Dns = (Get-TWCurrentDnsPreset) } } -Arguments @(, $script:TWDnsPresets) -Functions @('Get-TWNetSummary', 'Get-TWNetAdaptersForDns', 'Get-TWCurrentDnsPreset', 'Get-TWStaticDns') -Status 'Đang đọc cấu hình mạng…') | Select-Object -Last 1
    $sum = $res.Sum
    $ui.NetStatusText.Text = TT $(if ($sum) { $sum } else { 'Không đọc được cấu hình mạng.' })
    $cur = $res.Dns
    $ui.NetDnsCombo.Items.Clear()
    foreach ($k in $script:TWDnsPresets.Keys) {
        $it = New-Object System.Windows.Controls.ComboBoxItem; $it.Content = TT $($script:TWDnsPresets[$k].Name); $it.Tag = $k
        [void]$ui.NetDnsCombo.Items.Add($it)
        if ($k -eq $cur) { $ui.NetDnsCombo.SelectedItem = $it }
    }
    # DNS rieng (vd DNS cong ty) da luu truoc khi doi: cho quay lai. Dang dung DNS rieng thi khong chon san muc nao.
    $prev = if ($cur) { @(Get-TWPreviousDns) } else { @() }
    if ($prev.Count) {
        $it = New-Object System.Windows.Controls.ComboBoxItem; $it.Content = (TT 'DNS trước đó') + ' – ' + ($prev -join ', '); $it.Tag = 'previous'
        [void]$ui.NetDnsCombo.Items.Add($it)
    }
    $ui.NetDnsInfo.Text = TT $(if ($cur) { 'Đang dùng: ' + ($script:TWDnsPresets[$cur].Name -split ' – ')[0] } else { 'Đang dùng DNS riêng do bạn hoặc công ty đặt' })
    Stop-Busy
}
$ui.NetRefreshBtn.Add_Click({ Invoke-UI { Update-NetTab } })
$ui.NetTestBtn.Add_Click({ Invoke-UI {
    Start-Busy 'Đang kiểm tra Internet…'
    $ui.NetTestInfo.Text = TT $('Đang kiểm tra…')
    $r = @(Invoke-TWBackground -Script $script:TWInternetTest -Status 'Đang kiểm tra kết nối Internet…') | Select-Object -Last 1
    $ui.NetTestInfo.Text = TT $(if ($r) { Format-TWInternetTest $r } else { '' })
    Stop-Busy 'Đã kiểm tra Internet'
} })
$ui.NetDnsBtn.Add_Click({ Invoke-UI {
    if (Test-NeedAdmin) { return }
    $it = $ui.NetDnsCombo.SelectedItem
    if (-not $it) { [void](Show-Msg 'Hãy chọn một bộ DNS trong danh sách.'); return }
    if (-not (Confirm-Action "Đổi DNS thành: $($it.Content)?`nÁp dụng cho card mạng đang kết nối Internet. DNS riêng đang đặt (nếu có) được lưu lại để quay về.")) { return }
    Start-Busy 'Đang đổi DNS…'
    $done = @(Set-TWDnsPreset ([string]$it.Tag))
    Stop-Busy
    Update-NetTab
    [void](Show-Msg $(if ($done) { "Đã đổi DNS trên: $($done -join ', ')." } else { 'Không có card mạng nào đang kết nối để đổi DNS.' }))
} })

# ================= Sao luu: driver, Wi-Fi =================
Add-MaintCard 'Sao lưu & khôi phục driver' 'Xuất toàn bộ driver đang dùng (trừ driver có sẵn của Windows) ra thư mục, để cài lại nhanh sau khi cài lại Windows mà không cần tìm trên mạng.' @(
    @('Sao lưu driver…', {
        if (Test-NeedAdmin) { return }
        $dir = Select-TWFolder 'Chọn nơi lưu bản sao lưu driver (nên chọn ổ D: hoặc USB)'
        if (-not $dir) { return }
        $dest = Join-Path $dir ('Driver-{0}-{1:yyyyMMdd}' -f $env:COMPUTERNAME, (Get-Date))
        Export-TWDrivers $dest
        Write-TWLog "Sao lưu driver vào $dest" 'OK'
        [void](Show-Msg "Đang sao lưu driver vào:`n$dest`n`nTheo dõi tiến độ ở cửa sổ dòng lệnh vừa mở (vài phút).")
    }),
    @('Khôi phục driver…', {
        if (Test-NeedAdmin) { return }
        $dir = Select-TWFolder 'Chọn thư mục driver đã sao lưu'
        if (-not $dir) { return }
        try { Import-TWDrivers $dir } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning'); return }
        Write-TWLog "Khôi phục driver từ $dir" 'OK'
    })
) $ui.BackupPanel
Add-MaintCard 'Sao lưu mật khẩu Wi-Fi' 'Xuất các mạng Wi-Fi đã lưu kèm mật khẩu ra file .xml để nạp lại sau khi cài Windows. File chứa mật khẩu dạng chữ thường – hãy cất giữ cẩn thận.' @(
    @('Sao lưu Wi-Fi…', {
        $dir = Select-TWFolder 'Chọn nơi lưu hồ sơ Wi-Fi'
        if (-not $dir) { return }
        if (-not (Confirm-Action 'File sao lưu chứa mật khẩu Wi-Fi ở dạng đọc được. Chỉ lưu vào nơi an toàn (USB riêng, ổ của bạn). Tiếp tục?')) { return }
        $dest = Join-Path $dir ('WiFi-{0}-{1:yyyyMMdd}' -f $env:COMPUTERNAME, (Get-Date))
        $n = Export-TWWifiProfiles $dest
        [void](Show-Msg $(if ($n) { "Đã sao lưu $n mạng Wi-Fi vào:`n$dest" } else { 'Không có mạng Wi-Fi nào để sao lưu (máy không có Wi-Fi hoặc chưa lưu mạng nào).' }))
    }),
    @('Khôi phục Wi-Fi…', {
        $dir = Select-TWFolder 'Chọn thư mục chứa file hồ sơ Wi-Fi (.xml)'
        if (-not $dir) { return }
        try { $n = Import-TWWifiProfiles $dir } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning'); return }
        [void](Show-Msg "Đã khôi phục $n mạng Wi-Fi.")
    })
) $ui.BackupPanel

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
    $ui.PrnRoleHint.Text = TT $(if ($role -eq 'host') { 'Máy in cắm trực tiếp vào máy này và chia sẻ cho máy khác.' } else { 'Máy này in qua máy in được chia sẻ từ máy khác.' })
    Start-Busy 'Đang kiểm tra máy in và mạng LAN…'
    $pre = Get-TWPrintFixProbe
    if ($script:TWCancel) { Stop-Busy 'Đã dừng'; return }
    $keep = @{}; foreach ($r in $script:PrnRows) { if ($r.Selected) { $keep[$r.Tag.id] = $true } }
    $script:PrnRows.Clear()
    $need = 0
    foreach ($f in $script:PrnData.Fixes) {
        if ($f.role -ne 'both' -and $f.role -ne $role) { continue }
        Set-TWProgress "Đang kiểm tra: $($f.name)"
        $st = $null; try { $st = Get-TWPrintFixStatus $f $pre } catch { $st = [pscustomobject]@{ Ok = $false; Text = "Lỗi: $($_.Exception.Message)"; ByUs = $false } }
        $r = New-Row; $r.Tag = $f; $r.Tag2 = $st
        $r.Name = $f.name + $(if ($f.risk) { '  ⚠' } else { '' })
        $r.Group = $script:TWRoleText[[string]$f.role]
        $r.Extra = (@($f.codes) | Where-Object { $_ -like '0x*' }) -join ', '
        $r.Path = $st.Text
        $r.Status = if ($st.Ok -and $st.ByUs) { 'Đã sửa (hoàn tác được)' } elseif ($st.Ok) { 'Đã ổn' } elseif ($f.risk -or $f.optional) { 'Chỉ sửa khi gặp lỗi' } else { 'Cần sửa' }
        $r.Description = (TT $f.desc) + $(if ($f.risk) { "`n⚠ " + (TT $f.risk) } else { '' }) + $(if ($f.reboot) { ' ' + (TT 'Cần khởi động lại máy sau khi sửa.') } else { '' })
        if (-not $st.Ok -and -not $f.risk -and -not $f.optional) { $need++ }
        $r.Selected = $keep.ContainsKey($f.id) -or (-not $st.Ok -and -not $f.risk -and -not $f.optional)
        $script:PrnRows.Add($r)
    }
    $ui.PrnSummary.Text = TT $(if ($need) { "$need mục cần sửa" } else { 'Các mục cơ bản đã ổn' })
    $ui.PrnCntFixed.Text = TT $([string]@($script:PrnRows | Where-Object { $_.Status -like 'Đã sửa*' }).Count)
    $ui.PrnCntOk.Text = TT $([string]@($script:PrnRows | Where-Object { $_.Status -eq 'Đã ổn' }).Count)
    $ui.PrnCntWarn.Text = TT $([string]@($script:PrnRows | Where-Object { $_.Status -eq 'Chỉ sửa khi gặp lỗi' }).Count)
    $ui.PrnCntErr.Text = TT $([string]@($script:PrnRows | Where-Object { $_.Status -eq 'Cần sửa' }).Count)
    Stop-Busy $ui.PrnSummary.Text
}
$ui.PrnRoleHost.Add_Checked({ if (-not $script:PrnLoading) { Invoke-UI { Update-PrnList } } })
$ui.PrnRoleClient.Add_Checked({ if (-not $script:PrnLoading) { Invoke-UI { Update-PrnList } } })
$ui.PrnCheckBtn.Add_Click({ Invoke-UI { $script:PrnLogOn = $true; try { Update-PrnList } finally { $script:PrnLogOn = $false } } })
$script:ClickArgs = { New-Object System.Windows.RoutedEventArgs ([System.Windows.Controls.Button]::ClickEvent) }
$ui.PrnAutoBtn.Add_Click({ Invoke-UI {
    $script:PrnLogOn = $true
    try {
        Write-TWLog 'Quét & sửa máy in tự động…'
        Update-PrnList
        $need = @($script:PrnRows | Where-Object { $_.Status -eq 'Cần sửa' })
        if (-not $need) { Write-TWLog 'Không phát hiện mục nào cần sửa.' 'OK'; [void](Show-Msg 'Không phát hiện lỗi cần sửa. Nếu vẫn không in được, tra mã lỗi Windows báo ở tab Theo mã lỗi máy in.'); return }
        foreach ($r in $script:PrnRows) { $r.Selected = ($need -contains $r) }
    } finally { $script:PrnLogOn = $false }
    $ui.PrnFixBtn.RaiseEvent((& $script:ClickArgs))
} })
$ui.PrnLogClearBtn.Add_Click({ $ui.PrnLog.Clear() })

$ui.PrnErrBtn.Add_Click({ Invoke-UI {
    if (-not $script:PrnData) { Update-PrnList }
    $txt = [string]$ui.PrnErrCombo.Text
    $code = ($txt -split '[\s–-]+' | Where-Object { $_ } | Select-Object -First 1)
    $e = Find-TWPrintError $code $script:PrnData
    if (-not $e) { $ui.PrnErrInfo.Text = TT $("Chưa có hướng dẫn cho mã '$code'. Thử bấm Quét & Sửa ở tab Quét & sửa tự động, hoặc Xóa hàng đợi in ở tab Tiện ích."); return }
    $here = @(); $other = @()
    foreach ($r in $script:PrnRows) { $r.Selected = $false }
    foreach ($id in @($e.fixes)) {
        $row = $script:PrnRows | Where-Object { $_.Tag.id -eq $id } | Select-Object -First 1
        $fix = $script:PrnData.Fixes | Where-Object { $_.id -eq $id } | Select-Object -First 1
        if ($row) { if (-not $row.Tag2.Ok) { $row.Selected = $true; $here += $fix.name } }
        elseif ($fix) { $other += "$($fix.name) ($($script:TWRoleText[[string]$fix.role]))" }
    }
    $msg = "$($e.title): $($e.advice)"
    if ($here) { $msg += "`nĐã chọn sẵn trên máy này (tab Quét & sửa tự động): " + ($here -join '; ') + '. Bấm Sửa ngay các mục đã chọn.' } else { $msg += "`nTrên máy này các mục liên quan đều đã ổn." }
    if ($other) { $msg += "`nCần làm thêm trên máy kia: " + ($other -join '; ') + '.' }
    $ui.PrnErrInfo.Text = TT $($msg)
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
    $script:PrnLogOn = $true
    $ok = 0; $reboot = $false
    try {
        foreach ($r in $rows) {
            Set-TWProgress "Đang sửa: $($r.Tag.name)"
            Write-TWLog "Sửa: $($r.Tag.name)"
            try { if (Invoke-TWPrintFix $r.Tag) { $ok++; if ($r.Tag.reboot) { $reboot = $true } } } catch { Write-TWLog "$($r.Tag.name): $($_.Exception.Message)" 'ERROR' }
            $r.Selected = $false
        }
        Stop-Busy "Đã sửa $ok/$($rows.Count) mục"
        Update-PrnList
    } finally { $script:PrnLogOn = $false }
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

$ui.PrnErrFixBtn.Add_Click({
    $ui.PrnFixBtn.RaiseEvent((& $script:ClickArgs))
    $ui.PrnSub.SelectedIndex = 0
})
$ui.PrnClearQueueBtn.Add_Click({ Invoke-UI { Invoke-QuickFixCard 'print' } })
$ui.PrnSpoolPermBtn.Add_Click({ Invoke-UI {
    if (Test-NeedAdmin) { return }
    if (-not (Confirm-Action "Đặt lại quyền mặc định cho thư mục hàng đợi in (spool\PRINTERS) rồi chạy lại Print Spooler?`nDùng khi lệnh in bị treo ngay hoặc Spooler tự tắt sau khi chạy phần mềm dọn dẹp.")) { return }
    Start-Busy 'Đang khôi phục quyền Spooler…'
    $out = Reset-TWSpoolPermissions
    Stop-Busy 'Đã khôi phục quyền thư mục Spooler'
    [void](Show-Msg ("Đã khôi phục quyền thư mục Spooler.`n`n" + (@($out | Select-Object -Last 6) -join "`n")))
} })
$ui.PrnMgmtBtn.Add_Click({ Open-TWPrintManagement })
$ui.PrnSrvPropBtn.Add_Click({ Open-TWPrintServerProperties })
$ui.PrnPrintersBtn.Add_Click({ Start-Process control.exe 'printers' })
$ui.PrnCredMgrBtn.Add_Click({ Open-TWCredentialManager })
$ui.PrnAdvShareBtn.Add_Click({ Open-TWAdvancedSharing })
$ui.PrnWizardBtn.Add_Click({ Open-TWAddPrinterWizard })
$ui.PrnShareAllBtn.Add_Click({ Invoke-UI {
    if (Test-NeedAdmin) { return }
    $list = @(Get-TWPhysicalPrinters)
    if (-not $list) { [void](Show-Msg 'Không tìm thấy máy in thật nào cắm vào máy này (đã bỏ qua máy in ảo như PDF, XPS, OneNote).'); return }
    if (-not (Confirm-Action ("Chia sẻ các máy in sau cho máy khác trong mạng LAN?`n" + (Format-List @($list | ForEach-Object { $_.Name }))))) { return }
    Start-Busy 'Đang chia sẻ máy in…'
    $done = @(Enable-TWShareAllPrinters)
    Stop-Busy 'Đã chia sẻ máy in'
    [void](Show-Msg ("Kết quả:`n" + (Format-List $done) + "`n`nTrên máy khách: Sửa lỗi → Máy in → Tiện ích → nhập tên máy này ($env:COMPUTERNAME) → Kiểm tra máy chủ → Thêm máy in."))
} })
$ui.PrnLocalPortBtn.Add_Click({ Invoke-UI {
    if (Test-NeedAdmin) { return }
    $port = $ui.PrnLocalPort.Text
    try { $new = Add-TWLocalPrinterPort $port } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning'); return }
    Open-TWAddPrinterWizard
    [void](Show-Msg ("$(if ($new) { 'Đã tạo' } else { 'Đã có sẵn' }) cổng $($port.Trim()).`n`nTrong cửa sổ Add Printer: chọn 'Add a local printer or network printer with manual settings' → 'Use an existing port' → chọn $($port.Trim()) → chọn driver máy in."))
} })
$ui.PrnCredAddBtn.Add_Click({ Invoke-UI {
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $credXaml))
    $dlg.Owner = $window; Set-TWDarkTitle $dlg
    $c = @{}; foreach ($n in 'CrTarget', 'CrUser', 'CrPass', 'CrSave', 'CrClose') { $c[$n] = $dlg.FindName($n) }
    $c.CrTarget.Text = TT $($ui.PrnServer.Text.Trim().TrimStart('\').Split('\')[0])
    $c.CrClose.Add_Click({ $dlg.Close() })
    $c.CrSave.Add_Click({
        try {
            $t = Add-TWWindowsCredential $c.CrTarget.Text $c.CrUser.Text $c.CrPass.Password
            $c.CrPass.Clear()
            [void](Show-Msg "Đã lưu thông tin đăng nhập cho $t. Thử kết nối lại máy in / thư mục chia sẻ." 'OK' 'Information' $dlg)
            $dlg.Close()
        } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning' $dlg) }
    })
    [void]$dlg.ShowDialog()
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
    foreach ($p in @($res.Printers)) { $ci = New-Object System.Windows.Controls.ComboBoxItem; $ci.Content = TT $($p.ShareName); $ci.Tag = "\\$($res.Server)\$($p.ShareName)"; [void]$ui.PrnShareCombo.Items.Add($ci) }
    if ($ui.PrnShareCombo.Items.Count) { $ui.PrnShareCombo.SelectedIndex = 0; $lines += "Tìm thấy $($ui.PrnShareCombo.Items.Count) máy in chia sẻ. Chọn máy in rồi bấm Thêm máy in." }
    if ($res.Error) { $lines += $res.Error }
    $ui.PrnTestInfo.Text = TT $($lines -join "`n")
    Stop-Busy "Kiểm tra $srv xong"
} })

$ui.PrnAddBtn.Add_Click({ Invoke-UI {
    $sel = $ui.PrnShareCombo.SelectedItem
    if (-not $sel) { [void](Show-Msg 'Bấm Kiểm tra máy chủ rồi chọn máy in cần thêm.'); return }
    Start-Busy "Đang thêm máy in $($sel.Tag)… (có thể mất 1–2 phút để cài driver)"
    $conn = $sel.Tag
    $res = @(Invoke-TWBackground -Script { param($c) Add-TWSharedPrinter $c } -Arguments @($conn) -Functions @('Add-TWSharedPrinter', 'Get-TWPrintErrorCode', 'ConvertTo-TWErrorCode') -Status "Đang thêm máy in $conn…") | Select-Object -Last 1
    Stop-Busy
    if ($res -and $res.Ok) { Write-TWLog "Đã thêm máy in $conn" 'OK' } else { Write-TWLog "Không thêm được máy in $($conn): $(if ($res) { $res.Message } else { 'đã dừng' })" 'ERROR' }
    if ($res -and $res.Ok) { $ui.PrnTestInfo.Text = TT $("Đã thêm máy in $conn. Vào Cài đặt → Máy in để in thử."); [void](Show-Msg "Đã thêm máy in $conn."); return }
    $code = if ($res) { $res.Code } else { $null }
    $e = if ($code) { Find-TWPrintError $code $script:PrnData } else { $null }
    $ui.PrnTestInfo.Text = TT $("Không thêm được máy in: $(if ($res) { $res.Message } else { 'đã dừng' })")
    if ($e) {
        $ui.PrnErrCombo.Text = "$($e.code) – $($e.title)"
        $ui.PrnErrBtn.RaiseEvent((New-Object System.Windows.RoutedEventArgs ([System.Windows.Controls.Button]::ClickEvent)))
        [void](Show-Msg "Windows báo lỗi $($e.code). LAWindows đã chọn sẵn cách sửa ở tab Quét & sửa tự động – bấm Sửa mục đã chọn rồi thử thêm lại." 'OK' 'Warning')
    }
} })

# ================= Thiet lap =================
function Set-ComboByTag($Combo, $Value) {
    $Combo.SelectedIndex = -1
    foreach ($it in $Combo.Items) { if ([string]$it.Tag -eq [string]$Value) { $Combo.SelectedItem = $it; return } }
    # Gia tri le (vd 25 phut): them vao danh sach
    if ($null -ne $Value) {
        $it = New-Object System.Windows.Controls.ComboBoxItem; $it.Content = TT $("$Value phút"); $it.Tag = [string]$Value
        [void]$Combo.Items.Add($it); $Combo.SelectedItem = $it
    }
}
function Get-ComboTag($Combo) { if ($Combo.SelectedItem) { return [int]$Combo.SelectedItem.Tag } return -1 }

# ---- Dinh danh
function Update-IdentTab {
    $i = Get-TWIdentity
    $ui.IdName.Text = $(if ($i.PendingName) { $i.PendingName } else { $i.Name }); $ui.IdDesc.Text = $i.Description; $ui.IdWg.Text = $i.Workgroup
    $ui.IdOwner.Text = $i.Owner; $ui.IdOrg.Text = $i.Organization
    $ui.IdWg.IsEnabled = -not $i.PartOfDomain
    $ui.IdInfo.Text = TT $((@(
        $(if ($i.PendingName) { "Tên mới $($i.PendingName) sẽ có hiệu lực sau khi khởi động lại (tên hiện tại: $($i.Name))." }),
        $(if ($i.PartOfDomain) { "Máy đang vào domain $($i.Workgroup) – đổi domain do quản trị mạng làm." })
    ) | Where-Object { $_ }) -join ' ')
}
$ui.IdReloadBtn.Add_Click({ Invoke-UI { Update-IdentTab } })
$ui.IdSysBtn.Add_Click({ Start-Process SystemPropertiesComputerName.exe })
$ui.IdSaveBtn.Add_Click({ Invoke-UI {
    if (Test-NeedAdmin) { return }
    $n = $ui.IdName.Text.Trim()
    if (-not (Test-TWComputerName $n)) { [void](Show-Msg 'Tên máy chỉ gồm chữ không dấu, số và dấu gạch ngang (không ở đầu/cuối), tối đa 15 ký tự, không toàn số.' 'OK' 'Warning'); return }
    try { $restart = Set-TWIdentity $n $ui.IdDesc.Text.Trim() $ui.IdWg.Text.Trim().ToUpperInvariant() $ui.IdOwner.Text.Trim() $ui.IdOrg.Text.Trim() }
    catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning'); return }
    Update-IdentTab
    if ($restart) {
        if ((Show-Msg 'Đã lưu. Tên máy / Workgroup mới có hiệu lực sau khi khởi động lại. Khởi động lại ngay?' 'YesNo' 'Question') -eq 'Yes') { Start-Process shutdown.exe '/r /t 5' }
    } else { $ui.StatusText.Text = TT $('Đã lưu thông tin máy') }
} })

# ---- Tai khoan
$script:AccRows = New-Collection
$ui.AccGrid.ItemsSource = $script:AccRows
function Update-AccList {
    $list = @(Get-TWLocalAccounts)
    $script:AccRows.Clear()
    foreach ($a in ($list | Sort-Object @{ e = { -not $_.Enabled } }, @{ e = { $_.BuiltIn } }, Name)) {
        $r = New-Row; $r.Name = $a.Name + $(if ($a.FullName -and $a.FullName -ne $a.Name) { " ($($a.FullName))" } else { '' })
        $r.Group = if ($a.IsAdmin) { 'Administrator' } else { 'Người dùng' }
        $r.Status = if ($a.Enabled) { 'Đang dùng' } else { 'Bị khóa' }
        $r.Kind = if ($a.HasPassword) { 'Có' } else { 'Không' }
        if ($a.LastLogon) { $r.SortKey = $a.LastLogon.Ticks }
        $r.Version = if ($a.LastLogon) { $a.LastLogon.ToString('dd/MM/yyyy HH:mm') } else { '–' }
        $notes = @()
        if ($a.IsMe) { $notes += 'Đang đăng nhập' }
        if ($a.Sid -match '-500$') { $notes += 'Administrator có sẵn của Windows' }
        if ($a.Sid -match '-501$') { $notes += $(if ($a.Enabled) { 'Guest đang bật – ai cũng vào được, nên khóa' } else { 'Tài khoản khách' }) }
        if ($a.Enabled -and -not $a.HasPassword -and $a.Sid -notmatch '-501$') { $notes += 'Không có mật khẩu' }
        $r.Extra = $notes -join ' · '; $r.Tag = $a
        $script:AccRows.Add($r)
    }
    $on = @($list | Where-Object Enabled)
    $ui.AccSummary.Text = TT $("$($list.Count) tài khoản, $($on.Count) đang dùng, $(@($on | Where-Object IsAdmin).Count) có quyền Admin")
}
function Get-AccSelected {
    $r = $ui.AccGrid.SelectedItem
    if (-not $r) { [void](Show-Msg 'Hãy chọn một tài khoản trong danh sách.'); return $null }
    return $r.Tag
}
function Show-AccDialog([string]$Mode, $Account) {
    $dlg = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $accXaml))
    $dlg.Owner = $window; Set-TWDarkTitle $dlg
    $c = @{}; foreach ($n in 'AcHint', 'AcNameRow', 'AcName', 'AcPass', 'AcPass2', 'AcAdmin', 'AcOk', 'AcCancel') { $c[$n] = $dlg.FindName($n) }
    if ($Mode -eq 'pwd') {
        $dlg.Title = TT $("Đặt mật khẩu cho $($Account.Name)"); $c.AcNameRow.Visibility = 'Collapsed'; $c.AcAdmin.Visibility = 'Collapsed'; $c.AcOk.Content = TT $('Lưu')
        $c.AcHint.Text = TT $('Đặt mật khẩu mới. Để trống cả hai ô để bỏ mật khẩu. Lưu ý: tài khoản sẽ mất quyền truy cập file mã hóa EFS và mật khẩu đã lưu trong trình duyệt.')
    }
    $c.AcCancel.Add_Click({ $dlg.Close() })
    $c.AcOk.Add_Click({
        try {
            if ($c.AcPass.Password -ne $c.AcPass2.Password) { throw 'Hai lần nhập mật khẩu không khớp.' }
            if ($Mode -eq 'pwd') { Set-TWAccountPassword $Account $c.AcPass.SecurePassword }
            else { New-TWLocalAccount $c.AcName.Text.Trim() $c.AcPass.SecurePassword ([bool]$c.AcAdmin.IsChecked) }
            $c.AcPass.Clear(); $c.AcPass2.Clear()
            $dlg.Close()
        } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning' $dlg) }
    })
    [void]$dlg.ShowDialog()
}
$ui.AccRefreshBtn.Add_Click({ Invoke-UI { Update-AccList } })
$ui.AccNetplwizBtn.Add_Click({ Start-Process netplwiz.exe })
$ui.AccAddBtn.Add_Click({ Invoke-UI { if (Test-NeedAdmin) { return }; Show-AccDialog 'add' $null; Update-AccList } })
$ui.AccPwdBtn.Add_Click({ Invoke-UI {
    $a = Get-AccSelected; if (-not $a) { return }
    if (Test-NeedAdmin) { return }
    Show-AccDialog 'pwd' $a; Update-AccList
} })
$ui.AccAdminBtn.Add_Click({ Invoke-UI {
    $a = Get-AccSelected; if (-not $a) { return }
    if (Test-NeedAdmin) { return }
    $to = -not $a.IsAdmin
    if (-not (Confirm-Action "$(if ($to) { 'Cấp' } else { 'Bỏ' }) quyền Administrator cho $($a.Name)?$(if ($a.IsMe -and -not $to) { "`n`nĐây là tài khoản đang đăng nhập: sau khi đăng xuất sẽ không còn quyền quản trị." })")) { return }
    try { Set-TWAccountAdmin $a $to } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning') }
    Update-AccList
} })
$ui.AccToggleBtn.Add_Click({ Invoke-UI {
    $a = Get-AccSelected; if (-not $a) { return }
    if (Test-NeedAdmin) { return }
    try { Set-TWAccountEnabled $a (-not $a.Enabled) } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning') }
    Update-AccList
} })
$ui.AccDelBtn.Add_Click({ Invoke-UI {
    $a = Get-AccSelected; if (-not $a) { return }
    if (Test-NeedAdmin) { return }
    if (-not (Confirm-Action "Xóa tài khoản $($a.Name)? Không hoàn tác được. Thư mục C:\Users\$($a.Name) được giữ lại, xóa tay nếu không cần.")) { return }
    try { Remove-TWLocalAccount $a } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning') }
    Update-AccList
} })

# ---- Ca nhan hoa
$script:PsIcons = 'ThisPC', 'UserFiles', 'Network', 'Recycle', 'Control'
function Update-PersonalTab {
    $p = Get-TWPersonalization
    $ui.PsWinMode.SelectedIndex = $(if ($p.WinLight) { 0 } else { 1 }); $ui.PsAppMode.SelectedIndex = $(if ($p.AppsLight) { 0 } else { 1 })
    foreach ($k in $script:PsIcons) { $ui["PsIcon$k"].IsChecked = $p."Icon$k" }
}
$ui.PsReloadBtn.Add_Click({ Invoke-UI { Update-PersonalTab } })
$ui.PsSettingsBtn.Add_Click({ Start-Process 'ms-settings:personalization' })
$ui.PsTweaksBtn.Add_Click({ Show-TWPage 'TabTweaks' })
$ui.PsApplyBtn.Add_Click({ Invoke-UI {
    $w = [ordered]@{ WinLight = ($ui.PsWinMode.SelectedIndex -eq 0); AppsLight = ($ui.PsAppMode.SelectedIndex -eq 0) }
    foreach ($k in $script:PsIcons) { $w["Icon$k"] = [bool]$ui["PsIcon$k"].IsChecked }
    $explorer = Set-TWPersonalization ([pscustomobject]$w)
    if ($explorer) { Restart-TWExplorer }
    Update-PersonalTab
    $ui.StatusText.Text = TT $('Đã áp dụng cá nhân hóa')
    if ($script:TWThemeMode -eq 'auto' -and $w.AppsLight -ne $script:TWLight) { $ui.StatusText.Text += ' – LAWindows đổi màu theo Windows ở lần mở sau' }
} })

# ---- Pin & nguon
function Update-PowerTab {
    $b = Get-TWBatteryInfo
    $has = [bool]$b
    if ($has) {
        $ui.BatTitle.Text = TT $("$($b.Percent)%" + $(if ($b.Charging) { ' · đang sạc' } elseif ($b.Plugged) { ' · đang cắm sạc' } else { ' · dùng pin' }))
        $ui.BatBar.Value = $b.Percent
        $ui.BatBar.Foreground = $(if ($b.Percent -le 15) { TWC '#EF4444' } elseif ($b.Percent -le 30) { TWC '#F59E0B' } else { TWC '#14B8A6' })
        $lines = @()
        if ($b.Health -ge 0) { $lines += "Độ chai: còn $($b.Health)% dung lượng thiết kế ($([Math]::Round($b.Full / 1000, 1)) / $([Math]::Round($b.Design / 1000, 1)) Wh)" + $(if ($b.Health -lt 60) { ' – nên thay pin' } else { '' }) }
        if ($b.Minutes -gt 0 -and -not $b.Plugged) { $lines += "Còn khoảng $([Math]::Floor($b.Minutes / 60)) giờ $($b.Minutes % 60) phút" }
        $ui.BatInfo.Text = TT $($lines -join "`n")
    } else {
        $ui.BatTitle.Text = TT $('Máy không có pin'); $ui.BatBar.Visibility = 'Collapsed'
        $ui.BatInfo.Text = TT $('Máy bàn hoặc pin không được nhận. Báo cáo pin chỉ dùng cho laptop.')
    }
    $ui.BatReportBtn.IsEnabled = $has
    $vis = if ($has) { 'Visible' } else { 'Collapsed' }
    foreach ($n in 'PwMonDc', 'PwSleepDc', 'PwLidAc', 'PwLidDc', 'PwDcHead', 'PwLidLbl') { $ui[$n].Visibility = $vis }
    $ui.PwDcCol.Width = $(if ($has) { New-Object System.Windows.GridLength 1, 'Star' } else { New-Object System.Windows.GridLength 0 })
    Update-PowerInfo
    $o = Get-TWPowerOptions
    $ui.PwFast.IsChecked = ($o.FastStartup -and $o.Hibernate); $ui.PwHib.IsChecked = $o.Hibernate
    $ui.PwHibInfo.Text = TT $(if ($o.Hibernate) { 'File hiberfil.sys chiếm vài GB ổ C:. Tắt ngủ đông sẽ tắt luôn Fast Startup.' } else { 'Đang tắt – Fast Startup cũng không hoạt động.' })
    if ($o.Monitor) { Set-ComboByTag $ui.PwMonAc ([int]($o.Monitor.AC / 60)); Set-ComboByTag $ui.PwMonDc ([int]($o.Monitor.DC / 60)) }
    if ($o.Sleep) { Set-ComboByTag $ui.PwSleepAc ([int]($o.Sleep.AC / 60)); Set-ComboByTag $ui.PwSleepDc ([int]($o.Sleep.DC / 60)) }
    if ($o.Lid) { Set-ComboByTag $ui.PwLidAc $o.Lid.AC; Set-ComboByTag $ui.PwLidDc $o.Lid.DC }
}
$ui.BatReportBtn.Add_Click({ Invoke-UI {
    Start-Busy 'Đang tạo báo cáo pin…'
    try { $f = New-TWBatteryReport; Start-Process $f } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning') }
    Stop-Busy
} })
$ui.PwHib.Add_Click({ if (-not $ui.PwHib.IsChecked) { $ui.PwFast.IsChecked = $false } })
$ui.PwFast.Add_Click({ if ($ui.PwFast.IsChecked) { $ui.PwHib.IsChecked = $true } })
$ui.PwOptApplyBtn.Add_Click({ Invoke-UI {
    if (Test-NeedAdmin) { return }
    $o = Get-TWPowerOptions
    try {
        $hib = [bool]$ui.PwHib.IsChecked; $fast = [bool]$ui.PwFast.IsChecked
        if ($hib -ne $o.Hibernate) { Set-TWHibernate $hib }
        if ($fast -ne [bool]$o.FastStartup) { Set-TWFastStartup $fast }
    } catch { [void](Show-Msg $_.Exception.Message 'OK' 'Warning') }
    Update-PowerTab; $ui.StatusText.Text = TT $('Đã lưu cài đặt khởi động')
} })
$ui.PwTimeApplyBtn.Add_Click({ Invoke-UI {
    $has = $ui.PwMonDc.Visibility -eq 'Visible'
    Set-TWPowerTimeouts (Get-ComboTag $ui.PwMonAc) (Get-ComboTag $ui.PwSleepAc) $(if ($has) { Get-ComboTag $ui.PwMonDc } else { -1 }) $(if ($has) { Get-ComboTag $ui.PwSleepDc } else { -1 }) $(if ($has) { Get-ComboTag $ui.PwLidAc } else { -1 }) $(if ($has) { Get-ComboTag $ui.PwLidDc } else { -1 })
    Update-PowerTab; $ui.StatusText.Text = TT $('Đã đặt thời gian tắt màn hình / ngủ')
} })

# ---- Ban quyen
function Get-LevelBrush([string]$Level) {
    switch ($Level) { 'Tốt' { TWC '#4ADE80' } 'Nên xem' { TWC '#FBBF24' } 'Cần sửa' { TWC '#F87171' } default { TWC '#9CA3AF' } }
}
# Bang chi tiet cua mot san pham co key: key, kenh, Product ID, ma trang thai, thoi han, KMS, loi khuyen
function New-LicDetails($P) {
    $g = New-Object System.Windows.Controls.Grid; $g.Margin = '0,4,0,0'
    foreach ($w in 150, -1) { $c = New-Object System.Windows.Controls.ColumnDefinition; if ($w -gt 0) { $c.Width = $w }; $g.ColumnDefinitions.Add($c) }
    $rows = @(
        @('Key đã cài', "…$($P.PartialKey)  (5 ký tự cuối)"),
        @('Loại key', $P.Channel),
        @('Phiên bản giấy phép', $(if ($P.Family) { $P.Family } else { $P.Name })),
        @('Product ID', $P.ProductId),
        @('Kích hoạt', $P.StatusText),
        @('Mã trạng thái', "0x$($P.ReasonHex) – $($P.ReasonText)"),
        @('Thời hạn', $(if ($P.Status -eq 1 -and $P.GraceDays -le 0) { 'Vĩnh viễn' } elseif ($P.GraceDays -gt 0) { "Còn $($P.GraceDays) ngày" } else { 'Đã hết hạn dùng thử' })),
        @('Máy chủ KMS', $P.Kms)
    ) | Where-Object { $_[1] }
    $i = 0
    foreach ($r in $rows) {
        $g.RowDefinitions.Add((New-Object System.Windows.Controls.RowDefinition))
        $l = New-TB $r[0] 12 (TWC '#8B95A3'); $l.Margin = '0,2,0,2'; [System.Windows.Controls.Grid]::SetRow($l, $i); [void]$g.Children.Add($l)
        $col = if ($r[0] -eq 'Kích hoạt') { Get-LevelBrush $P.Level } else { TWC '#E5E7EB' }
        $v = New-TB $r[1] 12 $col; $v.Margin = '0,2,0,2'; $v.TextTrimming = 'None'; $v.TextWrapping = 'Wrap'
        [System.Windows.Controls.Grid]::SetRow($v, $i); [System.Windows.Controls.Grid]::SetColumn($v, 1); [void]$g.Children.Add($v)
        $i++
    }
    $sp = New-Object System.Windows.Controls.StackPanel
    [void]$sp.Children.Add($g)
    if ($P.Advice) {
        $a = New-TB ('→ ' + $P.Advice) 12 (Get-LevelBrush $(if ($P.Status -eq 1) { 'Thông tin' } else { 'Nên xem' })); $a.TextTrimming = 'None'; $a.TextWrapping = 'Wrap'; $a.Margin = '0,6,0,0'
        [void]$sp.Children.Add($a)
    }
    return $sp
}
function New-LicLine($P) {
    $sp = New-Object System.Windows.Controls.StackPanel; $sp.Margin = '0,0,0,10'
    [void]$sp.Children.Add((New-TB $P.Name 13 (TWC '#E5E7EB') 'SemiBold'))
    $st = New-TB $P.StatusText 12.5 (Get-LevelBrush $P.Level) 'SemiBold'; $st.Margin = '0,2,0,0'; [void]$sp.Children.Add($st)
    if ($P.PartialKey) { [void]$sp.Children.Add((New-LicDetails $P)) }
    else {
        $d = New-TB $P.Channel 12 (TWC '#8B95A3'); if ($P.Channel) { [void]$sp.Children.Add($d) }
    }
    return $sp
}
function Update-LicenseTab {
    Start-Busy 'Đang đọc thông tin bản quyền…'
    $r = @(Invoke-TWBackground -Functions Get-TWSppProducts, Get-TWLicenseStatusText, Get-TWLicenseReasonText, Get-TWLicenseAdvice, Get-TWChannelText, Get-TWOfficeInstall, Get-TWLicenseService, Get-TWCommercialApps, Get-TWAntivirus -Script {
        function Write-TWLog { }
        $script:TWWinAppId = '55c92734-d682-4d71-983e-d6ec3f16059f'; $script:TWOfficeAppId = '0ff1ce15-a989-479d-af46-f275c6370663'
        $script:TWCommercialPatterns = $args[0]; $script:TWLicenseReasons = $args[1]
        [pscustomobject]@{ Spp = @(Get-TWSppProducts); Office = Get-TWOfficeInstall; Svc = Get-TWLicenseService; Apps = @(Get-TWCommercialApps); Av = @(Get-TWAntivirus) }
    } -Arguments $script:TWCommercialPatterns, $script:TWLicenseReasons)
    $d = $r[0]
    if (-not $d) { Stop-Busy 'Không đọc được thông tin bản quyền'; return }
    $script:LicData = $d
    # Windows
    # Nhieu key Windows (hiem): uu tien key dang kich hoat
    $w = @($d.Spp | Where-Object Kind -eq 'Windows' | Sort-Object @{ e = { $_.Status -ne 1 } } | Select-Object -First 1)
    $os = (Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue).Caption
    $ui.LicWinName.Text = TT $($(if ($os) { $os -replace '^Microsoft ', '' } else { 'Windows' }))
    if ($w) {
        $w = $w[0]
        $ui.LicWinStatus.Text = TT $($w.StatusText); $ui.LicWinStatus.Foreground = Get-LevelBrush $w.Level
        $ui.LicWinMore.Children.Clear(); [void]$ui.LicWinMore.Children.Add((New-LicDetails $w))
    } else {
        $ui.LicWinStatus.Text = TT $('Chưa cài key – Windows chưa kích hoạt'); $ui.LicWinStatus.Foreground = Get-LevelBrush 'Cần sửa'; $ui.LicWinMore.Children.Clear()
    }
    $s = $d.Svc
    $ui.LicBiosInfo.Text = TT $(if ($s.BiosKeyMasked) { "Có key $($s.BiosKeyDesc) $($s.BiosKeyMasked) – dùng khi cài lại Windows cùng phiên bản với máy lúc mua." } else { 'Máy không có key Windows trong BIOS (máy ráp, máy ảo hoặc đời cũ).' })
    $ui.LicBiosBtn.IsEnabled = [bool]$s.BiosKeyMasked
    $ui.LicClrRearm.Content = TT $("Đặt lại thời gian dùng thử (slmgr /rearm) – cần khởi động lại · còn $($s.RearmCount) lượt")
    $ui.LicClrRearm.IsEnabled = $s.RearmCount -gt 0
    # Office
    $ui.LicOfficeList.Children.Clear()
    $off = @($d.Spp | Where-Object Kind -eq 'Office')
    foreach ($p in $off) { [void]$ui.LicOfficeList.Children.Add((New-LicLine $p)) }
    $o = $d.Office
    $info = @()
    if ($o.Installed) { $info += "Đã cài: $($o.Installed -join ', ')." }
    if ($o.ClickToRun) { $info += "Office Click-to-Run $($o.Version): $(($o.Products | ForEach-Object { $_ -replace 'Retail$|Volume$', '' }) -join ', ')." }
    if ($o.Subscription) { $info += 'Có giấy phép Microsoft 365 theo tài khoản – kiểm tra trong Word › Tệp › Tài khoản.' }
    if (-not $off -and -not $o.ClickToRun -and -not $o.OsppPath -and -not $o.Installed) { $info += 'Máy chưa cài Microsoft Office.' }
    elseif (-not $off -and -not $o.Subscription) { $info += 'Chưa có key Office trên máy – đăng nhập tài khoản Microsoft trong Word hoặc nhập key bên dưới.' }
    $ui.LicOfficeInfo.Text = TT $($info -join ' ')
    $ui.LicOfficeKeyRow.Visibility = $(if ($o.OsppPath) { 'Visible' } else { 'Collapsed' })
    # Phan mem khac
    $ui.LicAvList.Children.Clear()
    foreach ($a in $d.Av) {
        $lvl = if ($a.On -and $a.UpToDate) { 'Tốt' } elseif ($a.On) { 'Nên xem' } else { 'Thông tin' }
        [void]$ui.LicAvList.Children.Add((New-LicLine ([pscustomobject]@{ Name = "Diệt virus: $($a.Name)"; StatusText = $a.Text; Level = $lvl; Channel = ''; PartialKey = ''; Kms = '' })))
    }
    $rows = New-Collection
    foreach ($a in $d.Apps) {
        $x = New-Row; $x.Name = $a.Name; $x.Publisher = $a.Publisher; $x.Version = $a.Version
        $x.Extra = if ($a.Name -match 'WinRAR') { 'Dùng thử vô thời hạn – nhắc mua bản quyền' } elseif ($a.Name -match 'TeamViewer|AnyDesk|UltraViewer') { 'Miễn phí cho cá nhân, doanh nghiệp cần mua' } else { 'Cần giấy phép riêng' }
        $rows.Add($x)
    }
    $ui.LicAppGrid.ItemsSource = $rows
    $bad = @($d.Spp | Where-Object { $_.Level -ne 'Tốt' }).Count + $(if (-not $w) { 1 } else { 0 })
    Stop-Busy $(if ($bad) { "$bad sản phẩm chưa kích hoạt" } else { 'Windows và Office đã kích hoạt' })
}
$ui.LicRefreshBtn.Add_Click({ Invoke-UI { Update-LicenseTab } })
$ui.LicSettingsBtn.Add_Click({ Start-Process 'ms-settings:activation' })
$ui.LicKey.Add_TextChanged({
    # Tu them dau gach: ABCDE12345 -> ABCDE-12345
    $t = ($ui.LicKey.Text.ToUpperInvariant() -replace '[^A-Z0-9]', '')
    $f = (($t -split '(.{5})' | Where-Object { $_ }) -join '-')
    if ($f -ne $ui.LicKey.Text -and $t.Length -le 25) { $ui.LicKey.Text = $f; $ui.LicKey.CaretIndex = $f.Length }
})
function Invoke-LicAction([string]$Title, [scriptblock]$Action) {
    if (Test-NeedAdmin) { return }
    Start-Busy $Title
    try { $out = & $Action } catch { $out = $_.Exception.Message }
    Stop-Busy
    [void](Show-Msg ([string]$out).Trim())
    Update-LicenseTab
}
$ui.LicKeyBtn.Add_Click({ Invoke-UI {
    $k = $ui.LicKey.Text.Trim()
    if (-not (Test-TWProductKey $k)) { [void](Show-Msg 'Key phải có dạng XXXXX-XXXXX-XXXXX-XXXXX-XXXXX.' 'OK' 'Warning'); return }
    if (-not (Confirm-Action "Cài key …$($k.Substring(24)) và kích hoạt Windows qua Internet?")) { return }
    Invoke-LicAction 'Đang kích hoạt Windows…' { Install-TWWindowsKey $k }
    $ui.LicKey.Clear()
} })
$ui.LicBiosBtn.Add_Click({ Invoke-UI {
    if (-not (Confirm-Action 'Cài key Windows lưu trong BIOS và kích hoạt? Chỉ thành công khi phiên bản Windows đang cài khớp với key (vd Home với Home, Pro với Pro).')) { return }
    Invoke-LicAction 'Đang kích hoạt bằng key BIOS…' { $s = Get-TWLicenseService; if (-not $s.BiosKey) { throw 'Không đọc được key trong BIOS.' }; Install-TWWindowsKey $s.BiosKey }
} })
$ui.LicOfficeKeyBtn.Add_Click({ Invoke-UI {
    $k = $ui.LicOfficeKey.Text.Trim()
    if (-not (Test-TWProductKey $k)) { [void](Show-Msg 'Key phải có dạng XXXXX-XXXXX-XXXXX-XXXXX-XXXXX.' 'OK' 'Warning'); return }
    Invoke-LicAction 'Đang kích hoạt Office…' { Invoke-TWOfficeActivate $script:LicData.Office.OsppPath $k }
    $ui.LicOfficeKey.Clear()
} })
$ui.LicOfficeActBtn.Add_Click({ Invoke-UI { Invoke-LicAction 'Đang kích hoạt Office…' { Invoke-TWOfficeActivate $script:LicData.Office.OsppPath } } })
$ui.LicCleanBtn.Add_Click({ Invoke-UI {
    $acts = @()
    if ($ui.LicClrUpk.IsChecked) { $acts += 'Gỡ key Windows – Windows sẽ về chưa kích hoạt' }
    if ($ui.LicClrKms.IsChecked) { $acts += 'Xóa cấu hình máy chủ KMS' }
    if ($ui.LicClrRearm.IsChecked) { $acts += 'Đặt lại thời gian dùng thử' }
    if (-not $acts) { [void](Show-Msg 'Hãy tick chọn mục cần dọn.'); return }
    if (Test-NeedAdmin) { return }
    if (-not (Confirm-Action ("Thực hiện:`n" + (Format-List $acts) + "`n`nNếu gỡ key, cần key mới để kích hoạt lại."))) { return }
    $up = [bool]$ui.LicClrUpk.IsChecked; $km = [bool]$ui.LicClrKms.IsChecked; $ra = [bool]$ui.LicClrRearm.IsChecked
    Invoke-LicAction 'Đang dọn kích hoạt…' {
        $o = @()
        if ($up) { $o += Invoke-TWSlmgr @('/upk'); $o += Invoke-TWSlmgr @('/cpky') }
        if ($km) { $o += Invoke-TWSlmgr @('/ckms') }
        if ($ra) { $o += Invoke-TWSlmgr @('/rearm') }
        $o -join "`n"
    }
    foreach ($n in 'LicClrUpk', 'LicClrKms', 'LicClrRearm') { $ui[$n].IsChecked = $false }
} })

# ================= Thanh phan Windows (thu vien bo tro) =================
$script:PrqRows = New-Collection
$ui.PrqGrid.ItemsSource = $script:PrqRows
function Update-PrqList {
    Start-Busy 'Đang kiểm tra thành phần Windows…'
    $items = @(Get-TWPrereqStatus)
    $script:PrqRows.Clear()
    foreach ($p in $items) {
        $r = New-Row; $r.Name = $p.Name; $r.Group = $p.Group; $r.Version = $p.Version; $r.Description = $p.Desc; $r.Tag = $p
        $r.Status = switch ($p.State) { 'Cũ' { 'Bản cũ – nên cập nhật' } 'Không hỗ trợ' { 'Windows quá cũ' } default { $p.State } }
        $script:PrqRows.Add($r)
    }
    $miss = @($items | Where-Object { $_.State -in 'Thiếu', 'Cũ' })
    $need = @($miss | Where-Object Group -eq 'Cần thiết')
    $ui.PrqSummary.Text = TT $(if ($miss) { "Còn thiếu $($miss.Count) thành phần ($($need.Count) cần thiết)" } else { 'Máy đã đủ thành phần bổ trợ' })
    Stop-Busy $ui.PrqSummary.Text
}
# Cai danh sach thanh phan (doi tuong tu Get-TWPrereqStatus); tra ve so muc thanh cong
function Install-TWPrereqList($Items) {
    $ok = 0; $i = 0; $n = @($Items).Count; $reboot = $false
    foreach ($p in $Items) {
        $i++; if ($script:TWCancel) { break }
        Set-TWProgress "Đang cài thành phần ($i/$n): $($p.Name)" ($i / $n * 100)
        $row = $script:PrqRows | Where-Object { $_.Tag.Key -eq $p.Key } | Select-Object -First 1
        if ($row) { $row.Status = 'Đang cài…' }
        $res = Install-TWPrereq $p
        if ($row) { $row.Status = $res.Message }
        if ($res.Success) { $ok++; if ($res.Message -match 'khởi động lại') { $reboot = $true } }
    }
    $script:PrqNeedReboot = $script:PrqNeedReboot -or $reboot
    return $ok
}
$ui.PrqRefreshBtn.Add_Click({ Invoke-UI { Update-PrqList } })
$ui.PrqMissingBtn.Add_Click({ foreach ($r in $script:PrqRows) { $r.Selected = ($r.Tag.State -in 'Thiếu', 'Cũ') } })
$ui.PrqInstallBtn.Add_Click({ Invoke-UI {
    $sel = @(Get-Checked $script:PrqRows | Where-Object { $_.Tag.State -ne 'Không hỗ trợ' } | ForEach-Object { $_.Tag })
    if (-not $sel) { [void](Show-Msg 'Hãy tick chọn thành phần cần cài (bấm "Chọn mục còn thiếu").'); return }
    if (Test-NeedAdmin) { return }
    if (-not (Confirm-Action ("Tải từ Microsoft và cài:`n" + (Format-List @($sel | ForEach-Object { $_.Name }) 20) + "`n`nCó thể mất vài phút, máy cần Internet. Tiếp tục?"))) { return }
    Start-Busy 'Đang cài thành phần Windows…'
    $script:PrqNeedReboot = $false
    $ok = Install-TWPrereqList $sel
    Stop-Busy "Đã cài $ok/$($sel.Count) thành phần"
    Update-PrqList
    [void](Show-Msg ("Đã cài $ok/$($sel.Count) thành phần. Xem cột Trạng thái và trang Nhật ký." + $(if ($script:PrqNeedReboot) { "`n`nCần khởi động lại máy để hoàn tất." } else { '' })))
} })

$script:TabLoaders = @{
    TabPrint   = {
        if (-not $ui.PrnRoleHost.IsChecked -and -not $ui.PrnRoleClient.IsChecked) {
            $script:PrnLoading = $true
            Start-Busy 'Đang đọc máy in…'
            $shared = @(Invoke-TWBackground -Script { Get-Printer -ErrorAction SilentlyContinue | Where-Object { $_.Shared -and [string]$_.Type -eq 'Local' } | ForEach-Object { $_.Name } })
            if ($shared) { $ui.PrnRoleHost.IsChecked = $true } else { $ui.PrnRoleClient.IsChecked = $true }
            $script:PrnLoading = $false
        }
        Update-PrnList
    }
    TabApps    = { Update-AppList }
    TabInstall = { Update-InstInfo; if (-not $script:TabLoaded['TabApps']) { $script:TabLoaded['TabApps'] = $true; Update-AppList } else { Update-InstallRows } }
    TabPrereq  = { Update-PrqList }
    TabUpdates = { Invoke-UpdScan }
    TabStartup = { Update-StartupList }
    TabTweaks  = { Update-TweakStatus }
    TabBroken  = { Invoke-BrokenScan }
    TabSys     = { Update-SysInfo }
    TabHome    = { Update-Home }
    TabDash    = { Update-Dash; if (-not $script:TabLoaded['TabHome']) { $script:TabLoaded['TabHome'] = -not $script:TWLite; Update-Home -Fast:$script:TWLite } }   # may yeu: chua quet rac luc mo, mo Suc khoe may moi quet
    TabNet     = { Update-NetTab }
    TabDevices = { Update-DevList }
    TabProc    = { Update-ProcList }
    TabSvc     = { Update-SvcList }
    TabIdent   = { Update-IdentTab }
    TabAccounts = { Update-AccList }
    TabPersonal = { Update-PersonalTab }
    TabPower   = { Update-PowerTab }
    TabLicense = { Update-LicenseTab }
}
function Use-TabData([string]$Name) {
    if ($script:TabLoaded[$Name]) { return }
    $script:TabLoaded[$Name] = $true
    try { & $script:TabLoaders[$Name] } catch { $script:TabLoaded[$Name] = $false; throw }
    if ($script:TWCancel -and $Name -ne 'TabDash') { $script:TabLoaded[$Name] = $false }   # bam Dung giua chung: lan sau mo lai thi nap lai
}
# Doi trang hoac doi tab con: nap du lieu cua tab dang hien lan dau
$window.AddHandler([System.Windows.Controls.Primitives.Selector]::SelectionChangedEvent, [System.Windows.Controls.SelectionChangedEventHandler] {
    param($s, $e)
    $src = $e.OriginalSource
    if (-not ($src -is [System.Windows.Controls.TabControl])) { return }
    if ($src -ne $ui.Tabs -and ($script:SubOf.Values -notcontains [string]$src.Name)) { return }
    $n = Get-ActiveLeaf
    if (-not $n -or -not $script:TabLoaders.ContainsKey($n) -or $script:TabLoaded[$n]) { return }
    $script:PendingTab = $n
    [void]$window.Dispatcher.BeginInvoke([Action] { $t = $script:PendingTab; if ($t -and -not $script:TabLoaded[$t]) { Invoke-UI { Use-TabData $t } } }, [System.Windows.Threading.DispatcherPriority]::Background)
})

# ================= Tu cap nhat LAWindows tu GitHub =================
$script:UpdInfoLatest = $null
function Show-UpdateBanner($Info) {
    $script:UpdInfoLatest = $Info
    $ui.UpdateBanner.Content = TT $("⬆ Có bản mới v$($Info.Latest)")
    $ui.UpdateBanner.Visibility = 'Visible'
    Show-SideUpdateBadge $Info.Latest
}
# Nut nho duoi so phien ban (canh logo): hien khi biet co ban moi, ke ca khi da bam "De sau" o hop thoai cap nhat
function Show-SideUpdateBadge([string]$Latest) {
    if (-not $Latest -or (ConvertTo-TWVersionObj $Latest) -le (ConvertTo-TWVersionObj (Get-TWVersion))) { $ui.SideUpdateBtn.Visibility = 'Collapsed'; return }
    $ui.SideUpdateBtn.Content = TT $("Có bản mới v$Latest")
    $ui.SideUpdateBtn.Visibility = 'Visible'
}
$ui.SideUpdateBtn.Add_Click({ Invoke-UI { if ($script:UpdInfoLatest) { Invoke-SelfUpdate $script:UpdInfoLatest } else { Invoke-ManualUpdateCheck } } })
# Ban moi da biet tu lan kiem tra truoc: hien nut ngay khi mo
try { Show-SideUpdateBadge ([string](Get-TWSettings).latestVersion) } catch {}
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
    if (((Get-Date) - $last).TotalHours -lt 1) { return }
    try { $script:AutoUpdJob = Start-TWUpdateCheck } catch { return }
    $script:AutoUpdTimer = New-Object System.Windows.Threading.DispatcherTimer
    $script:AutoUpdTimer.Interval = [TimeSpan]::FromMilliseconds(700)
    $script:AutoUpdTimer.Add_Tick({
        if (-not $script:AutoUpdJob.Done) { return }
        $script:AutoUpdTimer.Stop()
        if ($script:AutoUpdJob.Error) { return }
        try {
            $info = ConvertFrom-TWReleaseJson $script:AutoUpdJob.Text
            $st = Get-TWSettings; $st.lastUpdateCheck = (Get-Date).ToString('o')
            $st | Add-Member -NotePropertyName latestVersion -NotePropertyValue $info.Latest -Force; Save-TWSettings $st
            if ($info.Newer) {
                $script:UpdInfoLatest = $info
                Show-SideUpdateBadge $info.Latest
                if ($info.Latest -ne $st.skipVersion) { Show-UpdateBanner $info; Write-TWLog "Có bản mới LAWindows v$($info.Latest)" }
            }
        } catch {}
    })
    $script:AutoUpdTimer.Start()
}

function Invoke-ManualUpdateCheck {
    Start-Busy 'Đang kiểm tra…'
    try { $info = Test-TWUpdate } catch { Stop-Busy; [void](Show-Msg ("Không kiểm tra được: " + $_.Exception.Message + "`n(Nếu kho GitHub chưa có bản phát hành nào thì đây là bình thường.)") 'OK' 'Warning'); return }
    Stop-Busy
    try { $st = Get-TWSettings; $st | Add-Member -NotePropertyName latestVersion -NotePropertyValue $info.Latest -Force; Save-TWSettings $st } catch {}
    Show-SideUpdateBadge $info.Latest
    if ($info.Newer) { Show-UpdateBanner $info; Invoke-SelfUpdate $info } else { [void](Show-Msg "Bạn đang dùng bản mới nhất (v$($info.Current)).") }
}
$cfgRepo = (Get-TWUpdateConfig).repo
$ui.AboutUpdateBtn.Add_Click({ Invoke-UI { Invoke-ManualUpdateCheck } })
$ui.AboutGithubBtn.Add_Click({ if ($cfgRepo) { Start-Process "https://github.com/$cfgRepo" } })
$ui.AboutChangesBtn.Add_Click({ if ($cfgRepo) { Start-Process "https://github.com/$cfgRepo/releases" } })
$ui.AboutAutoUpdChk.IsChecked = [bool](Get-TWSettings).autoCheckUpdate
$ui.AboutAutoUpdChk.Add_Click({ $st = Get-TWSettings; $st.autoCheckUpdate = [bool]$ui.AboutAutoUpdChk.IsChecked; Save-TWSettings $st })
$ui.AboutUninstBtn.Add_Click({ Invoke-UI {
    if (-not (Confirm-Action "Gỡ LAWindows khỏi máy?`n  • Xóa lịch dọn rác tự động (nếu có)`n  • Xóa lối tắt LAWindows trong Start Menu`n  • Xóa thư mục C:\Program Files\LAWindows`nLAWindows sẽ đóng lại sau khi gỡ.")) { return }
    # Trinh go chay rieng: cho cua so nay dong roi moi xoa thu muc cai
    $setup = Join-Path (Get-TWInstallDir) 'LAWindows-Setup.ps1'
    if (Test-Path -LiteralPath $setup) {
        Start-Process (Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe') -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', "`"$setup`"", '-Uninstall', '-Silent') -WorkingDirectory $env:WINDIR -WindowStyle Hidden
        Write-TWLog 'Đang gỡ LAWindows' 'OK'
    } else { try { Unregister-TWCleanSchedule } catch {} }
    $window.Close()
} })

# ================= Giao dien Sang / Toi =================
function Restart-TWApp {
    $ps = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    Start-Process $ps -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-WindowStyle', 'Hidden', '-File', "`"$(Join-Path $here 'LAWindows.ps1')`"", '-NoElevate') -WindowStyle Hidden
    $window.Close()
}
function Set-TWThemeMode([string]$Mode) {
    if ($Mode -eq $script:TWThemeMode -and ($Mode -eq 'auto' -or ($Mode -eq 'light') -eq $script:TWLight)) { return }
    $st = Get-TWSettings; $st | Add-Member -NotePropertyName theme -NotePropertyValue $Mode -Force; Save-TWSettings $st
    $script:TWThemeMode = $Mode
    Write-TWLog "Giao diện: $Mode"
    Update-ThemeControls
    $newLight = if ($Mode -eq 'auto') { [bool](Test-TWWindowsLight) } else { $Mode -eq 'light' }
    if ($newLight -eq $script:TWLight) { $ui.StatusText.Text = TT $('Đã lưu lựa chọn giao diện'); return }
    $name = if ($newLight) { 'Sáng' } else { 'Tối' }
    if (-not $script:Busy -and (Show-Msg "Mở lại LAWindows để chuyển sang giao diện $name?" 'YesNo' 'Question') -eq 'Yes') { Restart-TWApp }
    else { $ui.StatusText.Text = TT $("Giao diện $name sẽ áp dụng ở lần mở LAWindows sau") }
}
function Update-ThemeControls {
    $script:ThemeSync = $true
    foreach ($it in $ui.AboutThemeCombo.Items) { if ([string]$it.Tag -eq $script:TWThemeMode) { $ui.AboutThemeCombo.SelectedItem = $it } }
    $script:ThemeSync = $false
    Set-SegSelected $ui.ThemeLightBtn $script:TWLight
    Set-SegSelected $ui.ThemeDarkBtn (-not $script:TWLight)
}
# Nut gat o thanh ben: lua chon dang dung to mau nhan
function Set-SegSelected($Btn, [bool]$On) {
    if ($On) { $Btn.Background = (TWC '#134E4A'); $Btn.Foreground = (TWC '#F0FDFA') }
    else { $Btn.ClearValue([System.Windows.Controls.Control]::BackgroundProperty); $Btn.ClearValue([System.Windows.Controls.Control]::ForegroundProperty) }
}
Update-ThemeControls
$ui.ThemeLightBtn.Add_Click({ Invoke-UI { Set-TWThemeMode 'light' } })
$ui.ThemeDarkBtn.Add_Click({ Invoke-UI { Set-TWThemeMode 'dark' } })
$ui.AboutThemeCombo.Add_SelectionChanged({
    if ($script:ThemeSync -or -not $ui.AboutThemeCombo.SelectedItem) { return }
    $m = [string]$ui.AboutThemeCombo.SelectedItem.Tag
    Invoke-UI { Set-TWThemeMode $m }
})

# ================= Ngon ngu =================
# Doi ngon ngu can mo lai LAWindows (chu trong giao dien duoc dich luc nap)
function Set-TWLanguage([string]$Lang) {
    $st = Get-TWSettings; $st | Add-Member -NotePropertyName lang -NotePropertyValue $Lang -Force; Save-TWSettings $st
    Update-LangControls $Lang
    if ($Lang -eq $script:TWLang) { return }
    $q = if ($Lang -eq 'en') { "Switch LAWindows to English? LAWindows will restart.`n`nChuyển LAWindows sang tiếng Anh? LAWindows sẽ mở lại." } else { "Chuyển LAWindows sang tiếng Việt? LAWindows sẽ mở lại.`n`nSwitch LAWindows to Vietnamese? LAWindows will restart." }
    if ($script:Busy) { return }
    if (([System.Windows.MessageBox]::Show($window, $q, 'LAWindows', 'YesNo', 'Question')) -eq 'Yes') { Restart-TWApp }
}
function Update-LangControls([string]$Lang) {
    $script:ThemeSync = $true
    foreach ($it in $ui.AboutLangCombo.Items) { if ([string]$it.Tag -eq $Lang) { $ui.AboutLangCombo.SelectedItem = $it } }
    $script:ThemeSync = $false
    Set-SegSelected $ui.LangViBtn ($Lang -eq 'vi'); Set-SegSelected $ui.LangEnBtn ($Lang -eq 'en')
}
$ui.LangViBtn.ToolTip = 'Tiếng Việt'; $ui.LangEnBtn.ToolTip = 'English'
Update-LangControls $script:TWLang
$ui.LangViBtn.Add_Click({ Invoke-UI { Set-TWLanguage 'vi' } })
$ui.LangEnBtn.Add_Click({ Invoke-UI { Set-TWLanguage 'en' } })
$ui.AboutLangCombo.Add_SelectionChanged({
    if ($script:ThemeSync -or -not $ui.AboutLangCombo.SelectedItem) { return }
    Invoke-UI { Set-TWLanguage ([string]$ui.AboutLangCombo.SelectedItem.Tag) }
})


# ================= Che do nhe cho may cau hinh yeu =================
# Tu dong bat khi may <= 2 luong CPU hoac <= 4 GB RAM: cap nhat so lieu thua hon, do GPU it hon.
$script:TWLiteMode = [string](Get-TWSettings).lite
if ($script:TWLiteMode -notin 'on', 'off') { $script:TWLiteMode = 'auto' }
function Test-TWLowEndPc {
    $ram = 8GB; try { $ram = (Get-TWMemoryStatus).Total } catch {}
    return ([Environment]::ProcessorCount -le 2 -or $ram -le 4.3GB)
}
function Set-TWLiteEffective {
    $script:TWLite = if ($script:TWLiteMode -eq 'auto') { [bool](Test-TWLowEndPc) } else { $script:TWLiteMode -eq 'on' }
    $script:DashTimer.Interval = [TimeSpan]::FromSeconds($(if ($script:TWLite) { 4 } else { 2 }))
    $script:ProcTimer.Interval = [TimeSpan]::FromSeconds($(if ($script:TWLite) { 10 } else { 5 }))
    $script:ThemeSync = $true
    foreach ($it in $ui.AboutLiteCombo.Items) { if ([string]$it.Tag -eq $script:TWLiteMode) { $ui.AboutLiteCombo.SelectedItem = $it } }
    $script:ThemeSync = $false
    $ui.AboutLiteInfo.Text = TT $(if ($script:TWLite) { 'Đang bật: số liệu Tổng quan cập nhật mỗi 4 giây, đo GPU 20 giây/lần, danh sách tiến trình 10 giây/lần.' } elseif ($script:TWLiteMode -eq 'auto') { 'Đang tắt – máy đủ mạnh.' } else { 'Đang tắt.' })
}
Set-TWLiteEffective
$ui.AboutLiteCombo.Add_SelectionChanged({
    if ($script:ThemeSync -or -not $ui.AboutLiteCombo.SelectedItem) { return }
    $m = [string]$ui.AboutLiteCombo.SelectedItem.Tag
    $st = Get-TWSettings; $st | Add-Member -NotePropertyName lite -NotePropertyValue $m -Force; Save-TWSettings $st
    $script:TWLiteMode = $m; Set-TWLiteEffective
})

# ================= Thong ke an danh =================
$script:ThemeSync = $true
$ui.AboutStatsChk.IsChecked = Test-TWStatsEnabled
$script:ThemeSync = $false
if (-not (Get-TWStatsUrl)) { $ui.AboutStatsChk.IsEnabled = $false; $ui.AboutStatsInfo.Text = TT $('Bản này chưa cấu hình nơi nhận thống kê nên không gửi gì.') }
$onStats = {
    if ($script:ThemeSync) { return }
    Set-TWStatsEnabled ([bool]$ui.AboutStatsChk.IsChecked)
    Write-TWLog $(if ($ui.AboutStatsChk.IsChecked) { 'Bật gửi thống kê ẩn danh' } else { 'Tắt gửi thống kê ẩn danh' })
}
$ui.AboutStatsChk.Add_Checked($onStats); $ui.AboutStatsChk.Add_Unchecked($onStats)
function Request-StatsConsent {
    if (-not (Test-TWStatsNeedConsent)) { return }
    $yes = (Show-Msg "Cho phép LAWindows gửi thống kê ẩn danh để đếm số máy đang dùng?`n`nMỗi ngày tối đa một lần: mã máy ngẫu nhiên, phiên bản LAWindows, bản Windows, RAM, số luồng CPU, ngôn ngữ. Không gửi tên máy, tên người dùng hay file.`n`nĐổi lại lúc nào cũng được ở trang Giới thiệu." 'YesNo' 'Question') -eq 'Yes'
    Set-TWStatsEnabled $yes
    $script:ThemeSync = $true; $ui.AboutStatsChk.IsChecked = $yes; $script:ThemeSync = $false
}
function Start-StatsPingAsync {
    try { $script:StatsJob = Start-TWStatsPing } catch { return }
    if (-not $script:StatsJob) { return }
    $script:StatsTimer = New-Object System.Windows.Threading.DispatcherTimer
    $script:StatsTimer.Interval = [TimeSpan]::FromSeconds(1)
    $script:StatsTimer.Add_Tick({
        if (-not $script:StatsJob.Done) { return }
        $script:StatsTimer.Stop()
        try { [void](Complete-TWStatsPing $script:StatsJob) } catch {}
    })
    $script:StatsTimer.Start()
}

# ================= Nhat ky =================
$ui.LogOpenBtn.Add_Click({ Start-Process explorer.exe "`"$script:TWDataDir`"" })
$ui.LogClearBtn.Add_Click({ $ui.LogBox.Clear() })

# ================= Khoi dong ung dung =================
$ui.NavList.SelectedIndex = 0
$script:DashTimer.Start()
$window.Add_ContentRendered({
    Invoke-UI {
        Write-TWLog "LAWindows khởi động – $(Get-TWWindowsCaption) – Admin: $(Test-TWAdmin)"
        if ($script:TWMigratedData) { Write-TWLog 'Đã chép dữ liệu cũ của TidyWin (sao lưu, nhật ký, cài đặt) sang LAWindows' 'OK' }
        if (-not $RenderTo) { try { [void](Repair-TWBackgroundAppsPolicy) } catch {} }
        if (-not $RenderTo) { try { Invoke-TWLegacyCleanup } catch { Write-TWLog "Chuyển dữ liệu TidyWin cũ: $($_.Exception.Message)" 'WARN' } }
        Update-ScheduleInfo
        if (-not $RenderTo) {
            Start-AutoUpdateCheck; Start-StatsPingAsync
            # Ban vua cap nhat: ghi lai phien ban trong danh sach ung dung cua Windows
            try {
                if ($here.TrimEnd('\') -ieq (Get-TWInstallDir) -and (Test-TWAdmin) -and (Get-TWInstallEntryVersion) -ne (Get-TWVersion)) { Register-TWInstallEntry $here }
            } catch { Write-TWLog "Danh sách ứng dụng của Windows: $($_.Exception.Message)" 'WARN' }
            [void]$window.Dispatcher.BeginInvoke([Action] { Invoke-UI { if (Test-TWStatsNeedConsent) { Request-StatsConsent; Start-StatsPingAsync } } }, [System.Windows.Threading.DispatcherPriority]::ApplicationIdle)
        }
        if (-not $RenderTo) { [void]$window.Dispatcher.BeginInvoke([Action] { Invoke-UI { Use-TabData 'TabDash' } }, [System.Windows.Threading.DispatcherPriority]::Background) }
    }
})

if ($RenderTo) {
    $script:TWQa = [bool]$env:LAWINDOWS_I18N_QA -and [LAWindows.I18n]::On
    $script:TWQaRe = '[àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ]'
    if ($script:TWQa) { [LAWindows.I18n]::Track = $true; Remove-Item "$RenderTo-vi.txt", "$RenderTo-misses.txt" -ErrorAction SilentlyContinue }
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
    $shot = {
        param($tag)
        $window.UpdateLayout()
        $content = $window.Content
        $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap ([int]$content.ActualWidth), ([int]$content.ActualHeight), 96, 96, ([System.Windows.Media.PixelFormats]::Pbgra32)
        $rtb.Render($content)
        $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
        $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtb))
        $fs = [IO.File]::Create(('{0}-{1}.png' -f $RenderTo, $tag)); $enc.Save($fs); $fs.Close()
        if ($script:TWQa) {
            # Soat ban dich: ghi moi chu tieng Viet con hien tren man hinh
            $found = New-Object System.Collections.Generic.List[string]
            $walk = $null
            $walk = { param($v)
                if ($v -is [System.Windows.Controls.TextBlock] -and $v.Text -match $script:TWQaRe -and $v.IsVisible) { $found.Add($v.Text) }
                if ($v -is [System.Windows.FrameworkElement] -and $v.ToolTip -is [string] -and $v.ToolTip -match $script:TWQaRe) { $found.Add('[tooltip] ' + $v.ToolTip) }
                $n = [System.Windows.Media.VisualTreeHelper]::GetChildrenCount($v)
                for ($k = 0; $k -lt $n; $k++) { & $walk ([System.Windows.Media.VisualTreeHelper]::GetChild($v, $k)) }
            }
            & $walk $window
            $lines = @($found | Select-Object -Unique | ForEach-Object { "[$tag] " + ($_ -replace "`r?`n", ' ⏎ ') })
            if ($lines) { [IO.File]::AppendAllLines("$RenderTo-vi.txt", [string[]]$lines, (New-Object Text.UTF8Encoding $false)) }
        }
    }
    $names = @(); foreach ($p in $script:SubOf.Keys) { foreach ($it in $ui[$script:SubOf[$p]].Items) { $names += [string]$it.Name } }
    $names += 'PageMaint', 'PageLog', 'PageAbout'
    $i = 0
    foreach ($n in $names) {
        $i++
        Show-TWPage $n
        if ($script:TabLoaders.ContainsKey($n)) { Invoke-UI { Use-TabData $n } }
        Invoke-TestPump 400
        & $shot ('{0:D2}-{1}' -f $i, $n)
        if ($n -eq 'TabPrint') {
            foreach ($k in 1, 2) { $ui.PrnSub.SelectedIndex = $k; Invoke-TestPump 300; & $shot ('{0:D2}-{1}-{2}' -f $i, $n, $k) }
            $ui.PrnSub.SelectedIndex = 0
        }
        if ($n -eq 'TabDevices') {
            # Du lieu gia de xem bang khi may co thiet bi loi
            Show-DevRows @(Select-TWProblemDevices @(
                foreach ($x in @('Network Controller', '', 28, 'PCI\VEN_8086&DEV_2723&CC_0280'), @('Realtek Audio', 'MEDIA', 10, 'HDAUDIO\FUNC_01&VEN_10EC&DEV_0255'), @('Unknown USB Device (Device Descriptor Request Failed)', 'USB', 43, 'USB\DEVICE_DESCRIPTOR_FAILURE'), @('USB Camera', 'Camera', 22, 'USB\VID_046D&PID_0825')) {
                    [pscustomobject]@{ Name = $x[0]; Class = $x[1]; Maker = ''; Code = $x[2]; Service = ''; Id = $x[3]; HardwareIds = @($x[3]); CompatibleIds = @() }
                }))
            Invoke-TestPump 300; & $shot ('{0:D2}-{1}-1' -f $i, $n)
        }
    }
    if ($script:TWQa) { [IO.File]::WriteAllLines("$RenderTo-misses.txt", [string[]]@([LAWindows.I18n]::GetMisses() | ForEach-Object { $_ -replace "`r?`n", ' ⏎ ' }), (New-Object Text.UTF8Encoding $false)) }
    $window.Close()
    return
}

[void]$window.ShowDialog()
