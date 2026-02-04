@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface for EwayBill Print'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_EWAYBILLPRINT
  as select from    zew_ewaybill          as a
    left outer join zewaybillprint        as b on  a.bukrs    = b.bukrs
                                               and a.docno    = b.docno
                                               and a.doc_type = b.doc_type
                                               and a.gjahr    = b.gjahr
                                               and a.ebillno  = b.ebillno
    left outer join zei_invrefnum         as e on a.bukrs    = e.bukrs
                                               and a.docno    = e.docno
                                               and a.doc_type = e.doc_type
                                               and a.gjahr    = e.doc_year                                           
    left outer join I_BillingDocumentItem as c on a.docno = c.BillingDocument
    left outer join I_IN_BusinessPlaceTaxDetail as d on d.BusinessPlace = c.Plant 
{

  key a.bukrs     as Bukrs,
  key a.docno     as Docno,
  key a.doc_type  as DocType,
  key a.gjahr     as Gjahr,
  key a.ebillno   as Ebillno,
      a.egen_dat  as EgenDat,
      //      a.egen_time as EgenTime,
      a.vdfmdate  as Vdfmdate,
      a.vdfmtime  as Vdfmtime,
      //      a.vdtodate  as Vdtodate,
      //      a.vdtotime  as Vdtotime,
      a.status    as Status,
      a.ecan_dat  as EcanDat,
      a.ecan_time as EcanTime,
      a.ernam     as Ernam,
      a.erdat     as Erdat,
      a.uzeit     as Uzeit,
      a.aenam     as Aenam,
      a.aedat     as Aedat,
      e.irn       as Irn,
      //      b.base64_3  as Base643,
      //      b.xstring   as Xstring,
      case a.status
       when 'A'    then 'Active'
       when 'C'    then 'Cancelled'
       else 'Pending'
       end        as IrnStatus1,

      case a.status
      when 'A'    then 3
      when 'C'    then 1
      else 2
      end         as Criticality,
      c.Plant     as Plant,
      d.IN_GSTIdentificationNumber as Gstin
}
group by
  a.bukrs,
  a.docno,
  a.doc_type,
  a.gjahr,
  a.ebillno,
  a.egen_dat,
  a.vdfmdate,
  a.vdfmtime,
  a.status,
  a.ecan_dat,
  a.ecan_time,
  a.ernam,
  a.erdat,
  a.uzeit,
  a.aenam,
  a.aedat,
  e.irn,
  c.Plant,
  d.IN_GSTIdentificationNumber
