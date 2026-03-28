object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 674
  ClientWidth = 560
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 13
  object Panel1: TPanel
    Left = 0
    Top = 607
    Width = 560
    Height = 67
    Align = alBottom
    BevelKind = bkTile
    TabOrder = 0
    ExplicitTop = 374
    ExplicitWidth = 558
    object CloseTButton: TButton
      Left = 464
      Top = 21
      Width = 75
      Height = 25
      Caption = 'Close'
      TabOrder = 1
      OnClick = CloseTButtonClick
    end
    object ConvertBatchTButton: TButton
      Left = 357
      Top = 21
      Width = 91
      Height = 25
      Caption = 'Convert Batch'
      TabOrder = 0
      OnClick = ConvertBatchTButtonClick
    end
    object SingleFileTGroupBox: TGroupBox
      Left = 9
      Top = 6
      Width = 320
      Height = 51
      Caption = 'Single File'
      TabOrder = 2
      object DisplayTinyCadLibraryTButton: TButton
        Left = 15
        Top = 15
        Width = 138
        Height = 25
        Caption = 'Display TinyCad Library'
        TabOrder = 0
        OnClick = DisplayLibraryTButtonAClick
      end
      object DisplayKicadButton: TButton
        Left = 168
        Top = 15
        Width = 149
        Height = 25
        Caption = 'Display Kicad2 Conversion'
        TabOrder = 1
        OnClick = DisplayKicadTButtonClick
      end
    end
  end
  object Memo1: TMemo
    Left = 0
    Top = 0
    Width = 560
    Height = 607
    Align = alClient
    BevelKind = bkFlat
    ScrollBars = ssVertical
    TabOrder = 1
    ExplicitWidth = 558
    ExplicitHeight = 374
  end
end
