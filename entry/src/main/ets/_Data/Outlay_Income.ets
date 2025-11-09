export class Outlay_Income{
  pid?: number
  pout_in?: string
  ptype?: string
  pdate?: number
  pfunds?: string

  constructor( id: number,pout_in: string, type: string, date: number , funds: string){
    this.pid = id
    this.pout_in = pout_in
    this.ptype = type
    this.pdate = date
    this.pfunds = funds
  }

}