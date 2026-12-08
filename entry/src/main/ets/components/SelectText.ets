import { KeyStyle } from '../common/StyleConfiguration'
import { InputHandler } from '../model/KeyboardController'
import { FcitxTheme } from '../common/FcitxTheme'

// 文字选择键盘
@Component
export struct SelectText {
  @Link inputStyle: KeyStyle
  @Prop compact: boolean = false
  @StorageLink("pinyin") pinyin: string = ""
  @StorageLink("isMoreText") isMoreText: boolean = false
  @StorageLink("isKeySet") isKeySet: boolean = false
  @StorageLink("themeMode") themeMode: string = 'light'
  @State isChinese: boolean = AppStorage.get<boolean>("isChinese") ?? false
  build() {
    Column() {
      if (this.pinyin.length <= 0) {
        Row() {
          Stack() {
            // Image($rawfile('ic_keyboard.png'))
            //   .width(this.inputStyle.returnPicSize)
            //   .height(this.inputStyle.returnPicSize)
            //     //.fillColor(this.isKeySet ? '#0000FF' : '#333333')
            //   .onClick(() => {
            //     AppStorage.SetOrCreate('isKeySet', true);
            //   })
          }
          .width(this.inputStyle.downMenuWidth)
          .borderRadius(4)
          .height('100%')

          Blank()

          Stack() {
          }
          .width(this.inputStyle.downMenuWidth)
          .borderRadius(4)
          .height('100%')
        }
        .width('100%')
        .height(this.inputStyle.downMenuHeight)
        .padding(1)
        .backgroundColor(FcitxTheme.toolbarBg(this.themeMode))
        .borderWidth(0)
      } else {
        Flex({
          direction: FlexDirection.Row,
        }) {
            Grid() {
              LazyForEach(InputHandler.getInstance().getDataSource(), (item: string, index: number) => {
                GridItem() {
                  Column({ space: 1 }) {
                    Text(item)
                      .fontSize(this.compact ? 17 : 19)
                      .fontColor(FcitxTheme.textPrimary(this.themeMode))
                      .fontWeight(index === 0 ? FontWeight.Medium : FontWeight.Regular)
                      .textAlign(TextAlign.Center)
                  }
                  .onClick(() => {
                    //修复选择文字不对应问题
                    let indexTmp = 0
                    let allData = InputHandler.getInstance().getDataSource().getDataAll()
                    for (let i = 0; i < allData.length; i++) {
                      if (allData[i] == item) {
                        indexTmp = i
                      }
                    }
                    AppStorage.setOrCreate('isMoreText', false);
                    InputHandler.getInstance().insertText(item, this.isChinese, true, indexTmp);
                  })
                  .padding({ left: 10, right: 10 })
                  .backgroundColor(index === 0 ? FcitxTheme.functionKeyBg(this.themeMode) : Color.Transparent)
                  .borderRadius(6)
                }
              }, (item: string) => item)
            }
            .padding({ left: 10, right: 10 })
            .columnsGap('2%')
            .rowsGap('2%')
            .rowsTemplate('1fr')
            .scrollBar(BarState.Off)
            .onScrollIndex((_) => {

            })
            .width('90%')

          Flex({
            direction: FlexDirection.Column,
            alignItems: ItemAlign.Center,
            justifyContent: FlexAlign.SpaceAround
          }) {
            Stack() {
              Image($r("app.media.next"))
                .width(18)
                .height(18)
                .fillColor(FcitxTheme.textPrimary(this.themeMode))
            }.onClick(() => {
              AppStorage.setOrCreate('isMoreText', !this.isMoreText)
            })
          }
          .width(this.compact ? 32 : 44)
          .backgroundColor(FcitxTheme.toolbarBg(this.themeMode))
        }
        .width('100%')
      }
    }
    .height(this.pinyin.length <= 0 ? 0 : 30)
    .clip(true)
    .width('100%')
    .backgroundColor(FcitxTheme.toolbarBg(this.themeMode))
    .borderWidth({ bottom: 0.6 })
    .borderColor(FcitxTheme.subtleDivider(this.themeMode))
  }
}