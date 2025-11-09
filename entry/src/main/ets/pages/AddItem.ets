import { router } from '@kit.ArkUI'
import { name_icon } from '../_Data/name_icon'
import { _add } from '../_Data/Rdb'
import { common } from '@kit.AbilityKit'
import { Outlay_Income } from '../_Data/Outlay_Income'

@Entry
@Component
struct AddItem {

  @State Outlay: number = 10 //支出
  @State Income: number = 10 //收入

  @State Input: string = ''
  @State monthInput: string = '' // 月份输入
  @State dayInput: string = '' // 日期输入

  @State OutlayBtn: boolean = true
  @State IncomeBtn: boolean = false

  @State selected_outlay: number = 0
  @State selected_income: number = 0

  private context: common.UIAbilityContext =
    getContext(this) as common.UIAbilityContext

  @State private outlay_type: name_icon[] = [
    new name_icon(1,'早午晚餐',$rawfile('Grid_icon/早午晚餐.png')),
    new name_icon(2,'医疗',$rawfile('Grid_icon/医疗.png')),
    new name_icon(3,'交通运输',$rawfile('Grid_icon/交通运输.png')),
    new name_icon(4,'住房',$rawfile('Grid_icon/住房.png')),
    new name_icon(5,'零食烟酒',$rawfile('Grid_icon/零食烟酒.png')),
    new name_icon(6,'学习',$rawfile('Grid_icon/学习.png')),
    new name_icon(7,'通讯',$rawfile('Grid_icon/通讯.png')),
    new name_icon(8,'社交',$rawfile('Grid_icon/社交.png')),
    new name_icon(9,'投资支出',$rawfile('Grid_icon/投资支出.png')),
    new name_icon(10,'购物',$rawfile('Grid_icon/购物.png')),
    new name_icon(11,'娱乐',$rawfile('Grid_icon/娱乐.png')),
    new name_icon(12,'外借',$rawfile('Grid_icon/外借.png')),
    new name_icon(13,'其它支出',$rawfile('Grid_icon/其它.png'))
  ]

  @State private income_type: name_icon[] = [
    new name_icon(1,'工资',$rawfile('Grid_icon/income/工资.png')),
    new name_icon(2,'奖金',$rawfile('Grid_icon/income/奖金.png')),
    new name_icon(3,'利息',$rawfile('Grid_icon/income/利息.png')),
    new name_icon(4,'投资',$rawfile('Grid_icon/income/投资.png')),
    new name_icon(5,'兼职',$rawfile('Grid_icon/income/兼职.png')),
    new name_icon(6,'红包转账',$rawfile('Grid_icon/income/红包.png')),
    new name_icon(7,'借入',$rawfile('Grid_icon/income/借入入库.png')),
    new name_icon(8,'其他收入',$rawfile('Grid_icon/其它.png')),
  ]

  // 验证数字输入（月份和日期）
  private validateNumberInput(input: string): string {
    if (input === '') return ''
    // 移除非数字字符
    return input.replace(/[^\d]/g, '')
  }

  // 验证小数输入
  private validateDecimal(input: string): string {
    if (input === '') return ''

    // 移除非数字和小数点的字符
    let cleaned = input.replace(/[^\d.]/g, '')

    // 处理多个小数点
    const parts = cleaned.split('.')
    if (parts.length > 2) {
      cleaned = parts[0] + '.' + parts.slice(1).join('')
    }

    return cleaned
  }

  // 根据输入的月份和日期生成时间戳
  private generateTimestamp(): number {
    const currentYear = new Date().getFullYear()
    let month = parseInt(this.monthInput) || new Date().getMonth() + 1
    let day = parseInt(this.dayInput) || new Date().getDate()

    // 验证月份范围 (1-12)
    month = Math.max(1, Math.min(12, month))
    // 验证日期范围 (1-31)，这里简单处理，实际应该根据月份判断
    day = Math.max(1, Math.min(31, day))

    // 创建日期对象
    const date = new Date(currentYear, month - 1, day)
    return date.getTime()
  }

  private save(): string {
    let out_in = ''
    let type = ''
    let date = 0
    let funds = ''

    if (this.OutlayBtn) {
      out_in = '支出'
      type = this.outlay_type[this.selected_outlay].pname as string
    }
    if (this.IncomeBtn) {
      out_in = '收入'
      type = this.income_type[this.selected_income].pname as string
    }

    // 使用自定义日期或当前日期
    date = this.generateTimestamp()
    funds = this.Input

    console.log(`保存数据: out_in=${out_in}, type=${type}, date=${date}, funds=${funds}`)

    _add(this.context, out_in, type, date, funds)

    return 'type:' + type + ' date:' + date + ' funds:' + funds
  }

  build() {
    RelativeContainer() {
      Button(){
        Row({space: 5}){
          Image($rawfile('返回.png'))
            .width(24)
          Text('返回')
            .fontSize(16)
            .fontColor(Color.White)
        }
        .width('100%')
        .margin(10)
      }
      .width(80)
      .margin(10)
      .buttonStyle(ButtonStyleMode.NORMAL)
      .onClick(()=> {
        router.back()
      })

      Row(){
        Button(){
          Column(){
            Text('支出')
              .fontSize(18)
              .fontColor(Color.White)
            Divider()
              .color(Color.White)
              .strokeWidth(this.OutlayBtn? 3: 0)
          }
          .width('50%')
        }
        .height(60)
        .buttonStyle(ButtonStyleMode.NORMAL)
        .onClick(()=> {
          this.OutlayBtn = true
          this.IncomeBtn = false
        })

        Button(){
          Column(){
            Text('收入')
              .fontSize(18)
              .fontColor(Color.White)
            Divider()
              .color(Color.White)
              .strokeWidth(this.IncomeBtn? 3: 0)
          }
          .width('50%')
        }
        .height(60)
        .buttonStyle(ButtonStyleMode.NORMAL)
        .onClick(()=> {
          this.OutlayBtn = false
          this.IncomeBtn = true
        })
      }
      .id('bar')
      .alignRules({
        top: {anchor: '__container__', align: VerticalAlign.Top},
        middle: {anchor: '__container__', align: HorizontalAlign.Center}
      })
      .margin({top: 80})

      Column(){
        // 金额输入行
        Row(){
          Text('账单金额 :')
            .fontSize(18)
            .margin({left: 10, right: 30})
          TextInput({placeholder: '¥ 0.00'})
            .width('60%')
            .placeholderColor(Color.Gray)
            .textAlign(TextAlign.End)
            .onChange((value)=> {
              this.Input = this.validateDecimal(value)
            })
        }
        .margin(10)
        .justifyContent(FlexAlign.SpaceEvenly)

        Divider()
          .color(Color.Gray)
          .strokeWidth(1)
          .width('90%')

        // 日期输入行
        Row(){
          Text('日期 :')
            .fontSize(18)
            .margin({left: 10, right: 30})

          Row({ space: 5 }) {
            TextInput({ placeholder: 'M' })
              .width(60)
              .textAlign(TextAlign.Center)
              .maxLength(2)
              .onChange((value) => {
                this.monthInput = this.validateNumberInput(value)
                // 自动限制月份范围
                let month = parseInt(this.monthInput)
                if (month > 12) {
                  this.monthInput = '12'
                }
              })

            Text('月')
              .fontSize(16)
              .fontColor(Color.Gray)

            TextInput({ placeholder: 'D' })
              .width(60)
              .textAlign(TextAlign.Center)
              .maxLength(2)
              .onChange((value) => {
                this.dayInput = this.validateNumberInput(value)
                // 自动限制日期范围
                let day = parseInt(this.dayInput)
                if (day > 31) {
                  this.dayInput = '31'
                }
              })

            Text('日')
              .fontSize(16)
              .fontColor(Color.Gray)
          }
          .justifyContent(FlexAlign.Center)
        }
        .margin(10)
        .justifyContent(FlexAlign.SpaceEvenly)

        Divider()
          .color(Color.Gray)
          .strokeWidth(1)
          .width('90%')

        Stack(){
          this.buildGrid()
        }
      }
      .id('main')
      .width('90%')
      .height('60%')
      .backgroundColor(Color.White)
      .borderRadius(20)
      .border({radius:20, color: Color.Transparent})
      .alignRules({
        top: {anchor: 'bar', align: VerticalAlign.Bottom},
        middle: {anchor: 'bar', align: HorizontalAlign.Center}
      })
      .margin({top: 15})

      Column(){
        Button('保存',{type: ButtonType.Normal})
          .width(280)
          .backgroundColor(Color.Transparent)
          .onClick(()=> {
            if (this.Input === '') {
              console.log('请输入金额')
              return
            }
            this.save()
            router.pushUrl({
              url: 'pages/Index'
            })
          })
      }
      .width('80%')
      .height(48)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(Color.Orange)
      .borderRadius(20)
      .border({radius: 20, color: Color.Transparent})
      .alignRules({
        top: {anchor: 'main', align: VerticalAlign.Bottom},
        middle: {anchor: 'main', align: HorizontalAlign.Center}
      })
      .margin({top: 20})

    }
    .width('100%')
    .height('100%')
    .backgroundColor('#ff1e3246')
  }

  @Builder
  buildGrid(){
    if(this.OutlayBtn){
      Grid(){
        ForEach(this.outlay_type , (item: name_icon , index: number)=> {
          GridItem(){
            Button(){
              Column(){
                Image(item.picon)
                  .width(48)
                Text(item.pname)
                  .fontSize(18)
                  .fontColor(this.selected_outlay === index? Color.White: Color.Gray)
              }
              .width('100%').height('100%')
              .backgroundColor(this.selected_outlay === index? Color.Orange: Color.Transparent)
            }
            .buttonStyle(ButtonStyleMode.NORMAL)
            .width(80).height(70)
            .margin(3)
            .onClick(()=> {
              this.selected_outlay = index
            })
          }
          .alignSelf(ItemAlign.Center)
        })
      }
      .width('100%')
      .height('100%')
      .margin({top: 20, left: 10})
    }
    if(this.IncomeBtn){
      Grid(){
        ForEach(this.income_type , (item: name_icon , index: number)=> {
          GridItem(){
            Button(){
              Column(){
                Image(item.picon)
                  .width(48)
                Text(item.pname)
                  .fontSize(18)
                  .fontColor(this.selected_income === index? Color.White: Color.Gray)
              }
              .width('100%').height('100%')
              .backgroundColor(this.selected_income === index? Color.Orange: Color.Transparent)
            }
            .buttonStyle(ButtonStyleMode.NORMAL)
            .width(80).height(70)
            .margin(3)
            .onClick(()=> {
              this.selected_income = index
            })
          }
          .alignSelf(ItemAlign.Center)
        })
      }
      .width('100%')
      .height('100%')
      .margin({top: 20, left: 10})
    }
  }
}