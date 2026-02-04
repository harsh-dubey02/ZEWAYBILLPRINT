CLASS lhc_zi_ewaybillprint DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zi_ewaybillprint RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_ewaybillprint RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_ewaybillprint RESULT result.

    METHODS zprint FOR MODIFY
      IMPORTING keys FOR ACTION zi_ewaybillprint~zprint RESULT result.

ENDCLASS.

CLASS lhc_zi_ewaybillprint IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD zprint.

    TYPES: BEGIN OF ty_msg,
             typ(1)   TYPE c,
             vbeln    TYPE zchar10,
             msg(100) TYPE c,
           END OF ty_msg.
    DATA : lt_msg    TYPE STANDARD TABLE OF ty_msg,
           ls_msg    TYPE ty_msg,
           lv_base64 TYPE string.



    READ ENTITIES OF zi_ewaybillprint IN LOCAL MODE
        ENTITY zi_ewaybillprint
          ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(members).

    DATA(lt_keys) = keys.




    LOOP AT members ASSIGNING FIELD-SYMBOL(<fs>).
      DATA : update_lines TYPE TABLE FOR UPDATE zi_ewaybillprint,
             update_line  TYPE STRUCTURE FOR UPDATE zi_ewaybillprint.

*      update_line-%tky                   = <fs>-%tky.
*      update_line-base643                 = 'A'.
*      update_line-xstring                 = 'A' .


      DATA : json TYPE string.

      DATA: lv_url_get               TYPE string,
            lv_auth_body             TYPE string,
            lv_content_length_value  TYPE i,
            lv_http_return_code      TYPE i,
            lv_http_error_descr      TYPE string,
            lv_http_error_descr_long TYPE xstring,
            lv_xml_result_str        TYPE string,
            lv_response              TYPE string,
            lv_stat                  TYPE c,
            lv_doc_status            TYPE string,
            lv_error_response        TYPE string,
            lv_govt_response         TYPE string,
            lv_success               TYPE c,
            lv_ackno                 TYPE string,
            lv_ackdt(19)             TYPE c,
            lv_irn                   TYPE string,
            lv_signedinvoice         TYPE string,
            lv_signedqrcode          TYPE string,
            lv_status                TYPE string.

***************************************************EWAY BILL DETAILS RESPONSE STR **********************************************
      TYPES: BEGIN OF ty_item,
               itemno            TYPE i,
               productid         TYPE i,
               productname       TYPE string,
               productdesc       TYPE string,
               hsncode           TYPE i,
               quantity(13)      TYPE p DECIMALS 3,
               qtyunit           TYPE string,
               cgstrate(13)      TYPE p DECIMALS 2,
               sgstrate(13)      TYPE p DECIMALS 2,
               igstrate(13)      TYPE p DECIMALS 2,
               cessrate(13)      TYPE p DECIMALS 2,
               cessnonadvol(13)  TYPE p DECIMALS 2,
               taxableamount(13) TYPE p DECIMALS 2,
             END OF ty_item.

      TYPES: ty_item_tab TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.


      TYPES: BEGIN OF ty_vehicle,
               updmode          TYPE string,
               vehicleno        TYPE string,
               fromplace        TYPE string,
               fromstate        TYPE i,
               tripshtno        TYPE i,
               usergstintransin TYPE string,
               entereddate      TYPE string,
               transmode        TYPE string,
               transdocno       TYPE string,
               transdocdate     TYPE string,
               groupno          TYPE string,
             END OF ty_vehicle.

      TYPES: ty_vehicle_tab TYPE STANDARD TABLE OF ty_vehicle WITH EMPTY KEY.

      TYPES: BEGIN OF ty_ewaybill_ty,
               ewbno             TYPE string,
               ewaybilldate      TYPE string,
               genmode           TYPE string,
               usergstin         TYPE string,
               supplytype        TYPE string,
               subsupplytype     TYPE string,
               doctype           TYPE string,
               docno             TYPE string,
               docdate           TYPE string,

               fromgstin         TYPE string,
               fromtrdname       TYPE string,
               fromaddr1         TYPE string,
               fromaddr2         TYPE string,
               fromplace         TYPE string,
               frompincode       TYPE string,
               fromstatecode     TYPE string,

               togstin           TYPE string,
               totrdname         TYPE string,
               toaddr1           TYPE string,
               toaddr2           TYPE string,
               toplace           TYPE string,
               topincode         TYPE string,
               tostatecode       TYPE string,

               totalvalue        TYPE string,
               totinvvalue       TYPE string,
               cgstvalue         TYPE string,
               sgstvalue         TYPE string,
               igstvalue         TYPE string,
               cessvalue         TYPE string,

               transporterid     TYPE string,
               transportername   TYPE string,
               status            TYPE string,
               actualdist        TYPE string,
               novaliddays       TYPE string,
               validupto         TYPE string,
               extendedtimes     TYPE string,
               rejectstatus      TYPE string,
               vehicletype       TYPE string,

               actfromstatecode  TYPE string,
               acttostatecode    TYPE string,
               transactiontype   TYPE string,

               othervalue        TYPE string,
               cessnonadvolvalue TYPE string,

               itemlist          TYPE ty_item_tab,
               vehicllistdetails TYPE ty_vehicle_tab,
             END OF ty_ewaybill_ty.


      TYPES: BEGIN OF ty_root,
               eway_bill_details TYPE ty_ewaybill_ty,
               api_action        TYPE string,
             END OF ty_root.

      DATA : lv_json_st TYPE ty_root.


***************************************************EWAY BILL DETAILS RESPONSE STR **********************************************

      " Create HTTP client
      TRY.
          DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                   comm_scenario      = 'ZEWAYBILLPRINT'
                                       service_id     = 'ZEWAYBILLPRINT_GET_DETAILS_REST'
                                 ).

          DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( i_destination = lo_destination ).
          DATA(lo_request) = lo_http_client->get_http_request( ).


          lo_request->set_header_field( i_name  = 'Content-Type'
                                        i_value = 'application/json' ).

          lo_request->set_header_field( i_name  = 'Authorization'
                                        i_value = 'Token b62bf821e3a320ec9fb1fac56c99bf4df6874203' ).

          lo_request->set_header_field( i_name  = 'username'
                                        i_value = 'et_dnh_dadra_prod' ).

          lo_request->set_header_field( i_name  = 'gstin'
                                        i_value = '26AADCD5709P1Z9' ).

          lo_request->set_uri_path( |?ewbNo=632032590200| ).


*          lv_content_length_value = strlen( json ).
*
*          lo_request->set_text( i_text = json
*                                i_length = lv_content_length_value ).
          TRY.
              DATA(lo_response) = lo_http_client->execute( i_method = if_web_http_client=>get ).
              lv_xml_result_str = lo_response->get_text( ).
              lv_response = lv_xml_result_str.
            CATCH cx_web_http_client_error .
          ENDTRY.

          /ui2/cl_json=>deserialize(
             EXPORTING json = lv_xml_result_str
             CHANGING  data = lv_json_st-eway_bill_details ).
          IF lv_json_st-eway_bill_details-ewbno IS NOT INITIAL.
            lv_json_st-api_action = 'printewb'.

            DATA: ls_root TYPE ty_root,
                  lv_json TYPE string.

            /ui2/cl_json=>serialize(
              EXPORTING
                data        = lv_json_st
                pretty_name = /ui2/cl_json=>pretty_mode-low_case
              RECEIVING
                r_json      = lv_json ) .

            TRY.
                DATA(lo_destination_p) = cl_http_destination_provider=>create_by_comm_arrangement(
                                      comm_scenario      = 'ZEWAYBILLPRINT'
                                          service_id     = 'ZEWAYBILLPRINT_OUTSRV_REST'
                                    ).

                DATA(lo_http_client_p) = cl_web_http_client_manager=>create_by_http_destination( i_destination = lo_destination_p ).
                DATA(lo_request_p) = lo_http_client_p->get_http_request( ).



                lo_request_p->set_header_field( i_name  = 'Content-Type'
                                              i_value = 'application/json' ).

                lo_request_p->set_header_field( i_name  = 'Authorization'
                                              i_value = 'Token b62bf821e3a320ec9fb1fac56c99bf4df6874203' ).

                lo_request_p->set_header_field( i_name  = 'username'
                                              i_value = 'et_dnh_dadra_prod' ).

                lo_request_p->set_header_field( i_name  = 'gstin'
                                              i_value = '26AADCD5709P1Z9' ).

                lv_content_length_value = strlen( lv_json ).

                lo_request_p->set_text( i_text = lv_json
                                      i_length = lv_content_length_value ).


                TRY.
                    DATA(lo_response_p) = lo_http_client_p->execute( i_method = if_web_http_client=>post
                                                                        ).

                    DATA lv_data TYPE string.
                    DATA lv_data2 TYPE xstring.

                    DATA(lv_xstring) = lo_response_p->get_binary(  ).
                    lv_data = lo_response_p->get_binary(  ).
                    lv_data = lo_response_p->get_text(  ).
                    lv_data2 = lo_response_p->get_text(  ).


                    DATA lv_string3  TYPE string VALUE 'Hello Public Cloud'.
                    DATA lv_xstring4 TYPE xstring.

*                    lv_xstring4 = cl_abap_conv_codepage=>create_out( )->convert( lv_data ).


                    DATA(lv_base64_m) = cl_web_http_utility=>encode_x_base64( lv_xstring4 ).
                    DATA(lv_base64_n) = cl_web_http_utility=>encode_x_base64( lv_xstring ).
                    "1. String → XSTRING (UTF-8)
                    "1. String → XSTRING (UTF-8)
*                    lv_response = lv_xml_result_str.
*                    IF update_line-base643 IS NOT INITIAL AND lv_base64 IS NOT INITIAL .
*
*                      APPEND update_line TO update_lines.
*
*                      zbp_i_ewaybillprint=>gv_base64 = lv_base64 .
*                      zbp_i_ewaybillprint=>gv_xstring =  lv_xstring .
*
*                      MODIFY ENTITIES OF zi_ewaybillprint IN LOCAL MODE
*                      ENTITY zi_ewaybillprint
*                      UPDATE
*                      FIELDS ( base643 xstring )
*                                 WITH update_lines
*                         REPORTED reported
*                         FAILED failed
*                         MAPPED mapped.
*
*                    ENDIF.


                  CATCH cx_web_http_client_error .
                ENDTRY.

***                /ui2/cl_json=>deserialize(
***                   EXPORTING json = lv_xml_result_str
***                   CHANGING  data = lv_json_st-eway_bill_details ).

              CATCH cx_http_dest_provider_error.
            ENDTRY.

          ENDIF.
        CATCH cx_http_dest_provider_error .
      ENDTRY.

    ENDLOOP.

    LOOP AT lt_msg INTO ls_msg.
      IF ls_msg-typ = 'S'.
        APPEND VALUE #(   %cid = ls_msg-vbeln
                          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success
                                             text = 'Print Generated Succesfully' )
                                %element = VALUE #(  ebillno  = if_abap_behv=>mk-on  ) )
                                TO reported-zi_ewaybillprint.
      ELSEIF ls_msg-typ = 'E'.
        APPEND VALUE #(   %cid = ls_msg-vbeln
                          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success
                                             text = 'Error while generating Print' )
                                %element = VALUE #(  ebillno  = if_abap_behv=>mk-off  ) )
                                TO reported-zi_ewaybillprint.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_zi_ewaybillprint DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zi_ewaybillprint IMPLEMENTATION.

  METHOD save_modified.
*    DATA : wa_ewayprint TYPE zewaybillprint .
*    IF update-zi_ewaybillprint IS NOT INITIAL.
*
*      READ TABLE update-zi_ewaybillprint ASSIGNING FIELD-SYMBOL(<fs_read>) INDEX 1.
*      SELECT COUNT( * ) FROM zewaybillprint WHERE bukrs  = @<fs_read>-bukrs
*      AND docno = @<fs_read>-docno
*      AND doc_type = @<fs_read>-doctype
*      AND gjahr = @<fs_read>-gjahr
*      AND ebillno = @<fs_read>-ebillno.
*      IF sy-subrc IS INITIAL.
**        SELECT SINGLE * FROM zewaybillprint WHERE ebillno = @<fs_read>-ebillno INTO @DATA(ls_data).
*        UPDATE zewaybillprint    SET base64_3 = @zbp_i_ewaybillprint=>gv_base64 ,
*                                     xstring  = @zbp_i_ewaybillprint=>gv_xstring
*        WHERE ebillno  = @<fs_read>-ebillno
*          AND docno    = @<fs_read>-docno
*          AND doc_type = @<fs_read>-doctype
*          AND gjahr    = @<fs_read>-gjahr
*          AND bukrs    = @<fs_read>-bukrs.
*      ELSE.
*        wa_ewayprint-bukrs = <fs_read>-bukrs.
*        wa_ewayprint-ebillno = <fs_read>-ebillno .
*        wa_ewayprint-docno    = <fs_read>-docno .
*        wa_ewayprint-doc_type = <fs_read>-doctype .
*        wa_ewayprint-gjahr    = <fs_read>-gjahr .
*        wa_ewayprint-bukrs    = <fs_read>-bukrs.
*        wa_ewayprint-base64_3 = zbp_i_ewaybillprint=>gv_base64 .
*        wa_ewayprint-xstring = zbp_i_ewaybillprint=>gv_xstring .
*
*        MODIFY zewaybillprint FROM @wa_ewayprint .
*        CLEAR : wa_ewayprint .
*      ENDIF.
*    ENDIF.


  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
