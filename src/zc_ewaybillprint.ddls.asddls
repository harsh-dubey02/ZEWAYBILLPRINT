@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection for EwayBill Print'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
    }
define root view entity ZC_EWAYBILLPRINT
  provider contract transactional_query
  as projection on ZI_EWAYBILLPRINT
{

      @EndUserText.label: 'Company Code'
  key Bukrs,

      //  Criticality,

      @EndUserText.label: 'Document Number'
  key Docno,

      @EndUserText.label: 'Document Type'
  key DocType,

      @EndUserText.label: 'Fiscal Year'
  key Gjahr,

      @EndUserText.label: 'E-Way Bill Number'
  key Ebillno,

      @EndUserText.label: 'E-Way Bill Generation Date'
      EgenDat,

      //      @EndUserText.label: 'E-Way Bill Generation Time'
      //      EgenTime,

      @EndUserText.label: 'Validity From Date'
      Vdfmdate,

      @EndUserText.label: 'Validity From Time'
      Vdfmtime,

      //      @EndUserText.label: 'Validity To Date'
      //      Vdtodate,
      //
      //      @EndUserText.label: 'Validity To Time'
      //      Vdtotime,

      @EndUserText.label: 'E-Way Bill Status'
      Status,

      @EndUserText.label: 'Cancellation Date'
      EcanDat,

      @EndUserText.label: 'Cancellation Time'
      EcanTime,

      @EndUserText.label: 'Created By'
      Ernam,

      @EndUserText.label: 'Created On'
      Erdat,

      @EndUserText.label: 'Created Time'
      Uzeit,

      @EndUserText.label: 'Last Changed By'
      Aenam,

      @EndUserText.label: 'Last Changed On'
      Aedat,

      @EndUserText.label: 'Irn'
      Irn,

      @EndUserText.label: 'Base64 PDF Content'
      Plant,

      @EndUserText.label: 'Binary content'
      Gstin,

      IrnStatus1,
      Criticality
}
