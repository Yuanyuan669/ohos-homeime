import { KeyStyle } from '../common/StyleConfiguration'
import { FcitxTheme } from '../common/FcitxTheme'
import { InputHandler } from '../model/KeyboardController'

// 浮层候选卡片：在键盘上方展开的候选网格，键盘保持可见
@Component
export struct CandidateCard {
  @Link inputStyle: KeyStyle
  @StorageLink("themeMode") themeMode: string = 'light'
  @StorageLink("pinyin") pinyin: string = ''
  @StorageLink("isChinese") isChinese: boolean = true

  private accentColor(): string {
    return this.themeMode === 'dark' ? '#9DBBFF' : '#1e5fd6'
  }

  private close(): void {
    AppStorage.setOrCreate('isMoreText', false)
  }

  private choose(item: string): void {
    let indexTmp = 0
    let allData = InputHandler.getInstance().getDataSource().getDataAll()
    for (let i = 0; i < allData.length; i++) {
      if (allData[i] == item) {
        indexTmp = i
      }
    }
    this.close()
    InputHandler.getInstance().insertText(item, this.isChinese, true, indexTmp)
  }

  build() {
    Column() {
      Row() {
        Text(this.pinyin.length > 0 ? this.pinyin : '候选')
          .fontSize(13)
          .fontColor(FcitxTheme.textSecondary(this.themeMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
        Text('收起')
          .fontSize(12)
          .fontColor(FcitxTheme.textSecondary(this.themeMode))
          .padding({ left: 10, right: 10, top: 3, bottom: 3 })
          .backgroundColor(FcitxTheme.functionKeyBg(this.themeMode))
          .borderRadius(8)
          .onClick(() => {
            this.close()
          })
      }
      .width('100%')
      .height(32)
      .padding({ left: 14, right: 10 })

      Column()
        .width('100%')
        .height(0.6)
        .backgroundColor(FcitxTheme.subtleDivider(this.themeMode))

      Grid() {
        LazyForEach(InputHandler.getInstance().getDataSource(), (item: string, index: number) => {
          GridItem() {
            Text(item)
              .fontSize(18)
              .fontColor(index === 0 ? this.accentColor() : FcitxTheme.textPrimary(this.themeMode))
              .fontWeight(index === 0 ? FontWeight.Medium : FontWeight.Regular)
              .textAlign(TextAlign.Center)
              .height(36)
              .width('100%')
              .borderRadius(8)
              .backgroundColor(index === 0 ? FcitxTheme.letterKeyPressed(this.themeMode) :
                FcitxTheme.letterKeyBg(this.themeMode))
              .onClick(() => {
                this.choose(item)
              })
          }
        }, (item: string) => item)
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
      .rowsGap(6)
      .columnsGap(6)
      .padding({ left: 10, right: 10, top: 6, bottom: 8 })
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(FcitxTheme.toolbarBg(this.themeMode))
    .borderRadius({ topLeft: 16, topRight: 16 })
    .shadow({ radius: 10, color: FcitxTheme.shadowColor(this.themeMode), offsetY: -2 })
  }
}
