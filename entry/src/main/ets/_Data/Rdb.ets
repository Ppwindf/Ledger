import { relationalStore } from "@kit.ArkData"
import { Outlay_Income } from "./Outlay_Income"

export async function getRdb(context: Context): Promise<relationalStore.RdbStore> {
  let config: relationalStore.StoreConfig = {
    name: 'out_in.db',
    securityLevel: relationalStore.SecurityLevel.S1
  }

  let rdb = await relationalStore.getRdbStore(context, config)

  // 检查表是否存在，如果不存在则创建
  const sqlCreateTable = `
    CREATE TABLE IF NOT EXISTS out_in (
      pid INTEGER PRIMARY KEY AUTOINCREMENT,
      pout_in TEXT,
      ptype TEXT,
      pdate INTEGER,
      pfunds TEXT
    )
  `
  try {
    await rdb.executeSql(sqlCreateTable)
    console.log('表创建/检查完成')
  } catch (error) {
    console.error('创建表失败:', error)
  }

  return rdb
}

export async function _add(context: Context, pout_in: string, ptype: string, pdate: number, pfunds: string) {
  try {
    let rdb: relationalStore.RdbStore = await getRdb(context)
    let value: relationalStore.ValuesBucket = {
      'pout_in': pout_in,  // 添加支出/收入字段
      'ptype': ptype,
      'pdate': pdate,
      'pfunds': pfunds
    }
    console.log('插入数据:', value)
    let r = rdb.insertSync('out_in', value) as number
    console.log('插入成功，行ID:', r)
    return r
  } catch (error) {
    console.error('插入数据错误:', error)
    return -1
  }
}

export async function _select(context: Context) {
    console.log('开始查询数据库...')

  let rdb: relationalStore.RdbStore = await getRdb(context)
    console.log('数据库连接成功')

  let predicate: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('out_in')
    console.log('创建查询条件成功')

  let Out_In: Array<Outlay_Income> = []
  let sql = rdb.querySync(predicate)
  console.log('执行查询成功，结果集行数:', sql.rowCount)

  while (sql.goToNextRow()) {
    let pid = sql.getLong(sql.getColumnIndex('pid'))
    let pout_in = sql.getString(sql.getColumnIndex('pout_in'))
    let ptype = sql.getString(sql.getColumnIndex('ptype'))
    let pdate = sql.getLong(sql.getColumnIndex('pdate'))
    let pfunds = sql.getString(sql.getColumnIndex('pfunds'))

    console.log(`数据: pid=${pid}, pout_in=${pout_in}, ptype=${ptype}, pdate=${pdate}, pfunds=${pfunds}`)

    let out_in = new Outlay_Income(pid, pout_in, ptype, pdate, pfunds)
    Out_In.push(out_in)
  }
  return Out_In
}


export async function _del(context: Context, id: number): Promise<number> {
  try {
    let rdb: relationalStore.RdbStore = await getRdb(context)
    let predicate: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('out_in')
    predicate.equalTo('pid', id)

    let deletedRows = await rdb.delete(predicate)
    console.log(`删除成功，删除行数: ${deletedRows}`)
    return deletedRows
  } catch (error) {
    console.error('删除失败:', error)
    return -1
  }
}