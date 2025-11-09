'==========================================================================
'' Purpose: To add and retreive adjustments in General Ledger.

'' Who                             When                         What
''-----                         ---------                    ----------
''Karthik                       19-Feb-15                   Initial
''
''Karthik                       18-Aug-15                   Added paging to restrict fetching all records.
''
''Karthik                       27-Aug-15                   Added filter condition as mandatory to fetch records in GL grid and removed paging.
''
''Karthik                       24-Sep-15                   Changed tabindex for controls, restricted enter key on datepicker.
''
''Balkis                        06-Oct-15                   Disintegrate Model. 
''
''Karthik                       12-Oct-15                   Added RoundNum script function to round off decimal number.
''
''Karthik                       20-Jan-17                   Implemented F3, F8 option.
''
''Jone Selas N                  28-Apr-17                   Added InsertItemDisplay property to add records at the bottom.
''
''Vignesh Babu.S.S              05-May-17                   To change page into client side.
''
''Vignesh Babu.S.S              14-Jul-17                   To extend xml blob size while make an entry and measure credit and debit while blur in debit and credit columns
''
''Vignesh Babu.S.S              20-Jul-17                   To fix the special character issue in “memo” column.
''
''Karthik                       26-Sep-17                   Fixed issue with 'P_GL_ID' parameter type in ManageGLAdjustments webmethod.
''
''Saranya.A                     26-Jan-18                   To imlement Clear record funtionality
''
'' Jone Selas N                 14-Mar-18                   Removed the restriction of creating a new row on clicking Tab key in memo column and checked the basic functionalities.
''
'' Jone Selas N                 31-Dec-18                   Changed F6 and F3 option for copying the previous field.
''
'' Jone Selas N                 31-Dec-18                   Fixed F6 option issue and Changed the focus to ibAddNewGLAdjustments button.
''
'' Jone Selas N                 14-Jan-19                   Added delete option during insert and fixed F6 issue for retaining the record.
''
'' Saranya. A                   03-Mar-19                   Fixed(production issue) the total amount problem while clear option. 
''
'' Jone Selas N                 06-NOV-2019                 Moved account name column inside the grid and Removed Alt Account column.
''
'' Vijay. B                     06-NOV-2019                 To add ExportToExcel button in rgGLAdjustments.
''
'' Vijay. B                     15-NOV-2019                 To add ExportToPdf button in rgGLAdjustments.
''
'' Jone Selas N                 23-Mar-2020                 Change the datatype of oracleparameter from 'varchar' into 'char' for ErrMsg parameter - To fix the issue - Cut off varchar output oracle parameter in odac 12.2
''                                                          Also Changed the l_gl_id parameter from LongVarChar to Clob.
'' Jone Selas N                 15-Apr-2020                 Oracle DataAccess changes.
''
'' Jone Selas N                 26-Jun-2020                 Added Entered By and Entered Date column - Patrick's request.
''
'' Jone Selas N                 30-Jun-2020                 Added P_MODE in ManageGLAdjustments() to return glIds only during insert, since CLOB couldnt accept NULL during update.
''
'' Ramsekar K                   12-Oct-2020                 To fix Batch edit problem - Telerik latest version update - Telerik_UI_for_ASP.NET_AJAX_2020_3_915.
''============================================================================================================================================================================

Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class GeneralLedger_GLAdjustments
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not IsPostBack Then
            hfInsertedGLIDs.Value = ""
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGLAdjustments(ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression), ByVal InsertedGLIDs As String) As System.Collections.Generic.IList(Of GetGLAdjustmentsClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetGLAdjustmentsClass As New System.Collections.Generic.List(Of GetGLAdjustmentsClass)
        Dim l_GetGLAdjustmentsClass As New GetGLAdjustmentsClass
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccounting As New wsAccounting
        Dim l_sortExp As String = " gl_date DESC, gl_id DESC "
        con.ConnectionString = l_OracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetGLAdjustmentsClass.ErrMsg = "Session Expired"
            GetGLAdjustmentsClass.Add(l_GetGLAdjustmentsClass)
            Return GetGLAdjustmentsClass
        End If

        If sortExpression <> "" Then
            l_sortExp = sortExpression
        End If

        For Each expression As GridFilterExpression In filterExpression
            If expression.FieldName = "gl_date" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.IndexOf("-") = -1 Then
                        expression.FieldValue = expression.FieldValue.Substring(0, 2) + "-" + expression.FieldValue.Substring(2, 2) + "-" + expression.FieldValue.Substring(4)
                    End If
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "memo" Then
                expression.FieldName = "UPPER(" + expression.FieldName + ")"
            End If

            If expression.FieldName = "creation_date" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.IndexOf("-") = -1 Then
                        expression.FieldValue = expression.FieldValue.Substring(0, 2) + "-" + expression.FieldValue.Substring(2, 2) + "-" + expression.FieldValue.Substring(4)
                    End If
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpVal = wsAccounting.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        If l_filterExp = "" Then
            If InsertedGLIDs <> "" Then
                l_filterExp = " AND gl_id IN(" & InsertedGLIDs & ") AND gl_type = 'A' "
            Else
                l_filterExp = " AND gl_id = 0 AND gl_type = 'A' "
            End If
        Else
            l_filterExp = l_filterExp & " AND (gl_type = 'A') "
        End If

        Try
            query = " SELECT                                                        " &
                    "   q.*                                                         " &
                    " 	, SUM(amt_cr)  OVER () sum_credit	                        " &
                    " 	, SUM(amt_db) OVER () sum_debit                             " &
                    "     FROM (                                                    " &
                    "          SELECT                                               " &
                    " 	            gls.gl_date		gl_date                         " &
                    " 	            , acc.acc_num	acc_num                         " &
                    " 	            , gls.alt_accnt	alt_accnt                       " &
                    " 	            , gls.amount_db	amt_db                          " &
                    " 	            , gls.amount_cr	amt_cr                          " &
                    " 	            , gls.memo		memo                            " &
                    " 	            , gls.acc_id	acc_id                          " &
                    " 	            , acc.name		acc_name                        " &
                    " 	            , gls.gl_id		gl_id                           " &
                    " 	            , gls.gl_type	gl_type                         " &
                    "               , gls.created_by    created_by                  " &
                    "               , gls.creation_date creation_date               " &
                    "       FROM                                                    " &
                    " 	        GLS gls	                                            " &
                    " 	        JOIN ACCOUNTS acc ON (gls.acc_id = acc.acc_id))q    " &
                    "   WHERE  1=1 " & l_filterExp.ToUpper &
                    " ORDER BY  " & l_sortExp

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd

            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetGLAdjustmentsClass = New GetGLAdjustmentsClass
                l_GetGLAdjustmentsClass.gl_id = dr("gl_id").ToString
                l_GetGLAdjustmentsClass.acc_id = dr("acc_id").ToString
                l_GetGLAdjustmentsClass.gl_type = dr("gl_type").ToString
                l_GetGLAdjustmentsClass.gl_date = Format(dr("gl_date"), "MM-dd-yyyy")
                l_GetGLAdjustmentsClass.acc_num = dr("acc_num").ToString
                If dr("alt_accnt").ToString <> "" Then
                    l_GetGLAdjustmentsClass.alt_accnt = dr("alt_accnt").ToString
                Else
                    l_GetGLAdjustmentsClass.alt_accnt = " "
                End If
                l_GetGLAdjustmentsClass.amt_db = String.Format("{0:n2}", dr("amt_db"))
                l_GetGLAdjustmentsClass.amt_cr = String.Format("{0:n2}", dr("amt_cr"))
                l_GetGLAdjustmentsClass.sum_credit = String.Format("{0:n2}", dr("sum_credit"))
                l_GetGLAdjustmentsClass.sum_debit = String.Format("{0:n2}", dr("sum_debit"))
                If dr("memo").ToString <> "" Then
                    l_GetGLAdjustmentsClass.memo = dr("memo").ToString
                Else
                    l_GetGLAdjustmentsClass.memo = " "
                End If
                l_GetGLAdjustmentsClass.acc_name = dr("acc_name").ToString
                l_GetGLAdjustmentsClass.created_by = dr("created_by").ToString
                l_GetGLAdjustmentsClass.creation_date = Format(dr("creation_date"), "MM-dd-yyyy")
                l_GetGLAdjustmentsClass.ErrMsg = "SUCCESS"
                GetGLAdjustmentsClass.Add(l_GetGLAdjustmentsClass)
            Next

        Catch ex As Exception
            l_GetGLAdjustmentsClass = New GetGLAdjustmentsClass
            l_GetGLAdjustmentsClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetGLAdjustmentsClass.Add(l_GetGLAdjustmentsClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetGLAdjustmentsClass
    End Function

    Public Class GetGLAdjustmentsClass
        Private _gl_id As Int32
        Private _acc_id As Int32
        Private _gl_date As String
        Private _gl_type As String
        Private _acc_num As String
        Private _alt_accnt As String
        Private _amt_db As String
        Private _amt_cr As String
        Private _memo As String
        Private _acc_name As String
        Private _sum_credit As String
        Private _sum_debit As String
        Private _created_by As String
        Private _creation_date As String
        Private _ErrMsg As String

        Public Property gl_id As Int32
            Get
                Return _gl_id
            End Get
            Set(ByVal value As Int32)
                If Me._gl_id <> value Then
                    Me._gl_id = value
                End If
            End Set
        End Property

        Public Property acc_id As Int32
            Get
                Return _acc_id
            End Get
            Set(ByVal value As Int32)
                If Me._acc_id <> value Then
                    Me._acc_id = value
                End If
            End Set
        End Property

        Public Property gl_type As String
            Get
                Return Me._gl_type
            End Get
            Set(ByVal value As String)
                If Me._gl_type <> value Then
                    Me._gl_type = value
                End If
            End Set
        End Property

        Public Property gl_date As String
            Get
                Return Me._gl_date
            End Get
            Set(ByVal value As String)
                If Me._gl_date <> value Then
                    Me._gl_date = value
                End If
            End Set
        End Property

        Public Property acc_num As String
            Get
                Return Me._acc_num
            End Get
            Set(ByVal value As String)
                If Me._acc_num <> value Then
                    Me._acc_num = value
                End If
            End Set
        End Property

        Public Property alt_accnt As String
            Get
                Return Me._alt_accnt
            End Get
            Set(ByVal value As String)
                If Me._alt_accnt <> value Then
                    Me._alt_accnt = value
                End If
            End Set
        End Property

        Public Property amt_db As String
            Get
                Return Me._amt_db
            End Get
            Set(ByVal value As String)
                If Me._amt_db <> value Then
                    Me._amt_db = value
                End If
            End Set
        End Property

        Public Property amt_cr As String
            Get
                Return Me._amt_cr
            End Get
            Set(ByVal value As String)
                If Me._amt_cr <> value Then
                    Me._amt_cr = value
                End If
            End Set
        End Property

        Public Property memo As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property acc_name As String
            Get
                Return Me._acc_name
            End Get
            Set(ByVal value As String)
                If Me._acc_name <> value Then
                    Me._acc_name = value
                End If
            End Set
        End Property

        Public Property sum_credit As String
            Get
                Return Me._sum_credit
            End Get
            Set(ByVal value As String)
                If Me._sum_credit <> value Then
                    Me._sum_credit = value
                End If
            End Set
        End Property

        Public Property sum_debit As String
            Get
                Return Me._sum_debit
            End Get
            Set(ByVal value As String)
                If Me._sum_debit <> value Then
                    Me._sum_debit = value
                End If
            End Set
        End Property

        Public Property created_by As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property creation_date As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GL_Validate() As String
        Dim l_oracleConnStr As New ConnString
        Dim query As String
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim dsGLS As New DataSet
        Dim daGLS As New OracleDataAdapter
        Dim returnVal As String = ""
        Try
            query = "SELECT" &
                            " TRUNC(gl_date)    gl_date" &
                            ",SUM(amount_db)    db" &
                            ",SUM(amount_cr)    cr" &
                            ",count(*)          cnt" &
                        " FROM" &
                            " GLS" &
                        " WHERE" &
                            " gl_type='A'" &
                        " GROUP BY" &
                            " TRUNC(gl_date)" &
                        " HAVING" &
                            " SUM(amount_db) <> SUM(amount_cr)"
            cmd = New OracleCommand(query, con)
            daGLS.SelectCommand = cmd
            daGLS.Fill(dsGLS)

            returnVal = "SUCCESS"
            For Each row In dsGLS.Tables(0).Rows
                returnVal = returnVal + "||" + row("gl_date") + "|" + row("db").ToString + "|" + row("cr").ToString
            Next
        Catch ex As Exception
            returnVal = ex.Message.ToString.Replace("""", "'")
        Finally
            dsGLS.Clear()
            daGLS.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return returnVal
    End Function
    ''Added P_MODE to return glIds only during insert, since CLOB couldnt accept NULL during update. Added by Jone Selas N on 30-Jun-2020
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageGLAdjustments(ByVal GlAdjustXml As String) As String
        Dim l_oracleConnStr As New ConnString
        Dim query As String
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim dsGLS As New DataSet
        Dim daGLS As New OracleDataAdapter
        Dim returnVal As String = "SUCCESS"
        Dim ErrMsg, l_gl_id, l_mode As OracleParameter
        Dim glIds As String
        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleDbType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleClob = DirectCast(cmd.Parameters(0).Value, OracleClob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(GlAdjustXml)
            templob.Write(tempbuf, 0, tempbuf.Length)
            trans.Commit()
            cmd.Dispose()

            query = "  DECLARE                                                                                      " &
                "       l_gl_id NUMBER ;                                                            " &
                "       l_gl_id_str VARCHAR2(4000) ;                                                            " &
                "       l_clob  CLOB  ;                                                                 " &
                " BEGIN	                                                                                            " &
                "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;                                                        " &
                "   l_clob := :P_GL_ADJ_XML ;                                                                       " &
                " 	FOR rec IN (	                                                                                " &
                " 		SELECT	                                                                                    " &
                " 			EXTRACTVALUE(VALUE(X),'gl_adj/rec_mode')				                    rec_mode	" &
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/gl_id')						                gl_id	    " &
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/gl_date')					                gl_date	    " &
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/acc_id')					                acc_id	    " &
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/gl_type')					                gl_type	    " &
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/alt_account')    			                alt_accnt	" &
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/amount_db')					                amount_db	" &
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/amount_cr')					                amount_cr	" &
                " 			, backst_pkg.reset_db_string_xml(EXTRACTVALUE(VALUE(X),'gl_adj/memo'))		memo	    " &
                " 		FROM	                                                                                    " &
                " 			TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('gl_adjs/gl_adj'))) X	                        " &
                " 		)	                                                                                        " &
                " 		LOOP	                                                                                    " &
                " 			IF rec.rec_mode = 'INSERT' THEN	                                                        " &
                " 				INSERT INTO gls (	                                                                " &
                " 					gl_date	                                                                        " &
                " 					, acc_id	                                                                    " &
                " 					, gl_type	                                                                    " &
                " 					, alt_accnt	                                                                    " &
                " 					, amount_db	                                                                    " &
                " 					, amount_cr	                                                                    " &
                " 					, memo )	                                                                    " &
                " 				VALUES (	                                                                        " &
                " 					rec.gl_date	                                                                    " &
                " 					, rec.acc_id	                                                                " &
                " 					, rec.gl_type	                                                                " &
                " 					, rec.alt_accnt	                                                                " &
                " 					, rec.amount_db	                                                                " &
                " 					, rec.amount_cr	                                                                " &
                " 					, rec.memo	                                                                   " &
                " 					) 	 RETURNING gl_id INTO l_gl_id  ;                                           " &
                "                   IF  l_gl_id_str IS NOT NULL THEN                                                    " &
                "                       l_gl_id_str := l_gl_id_str  || ',' || l_gl_id ;                           " &
                "                    ELSE                                                                           " &
                "                        l_gl_id_str := l_gl_id ;                                             " &
                "                   END IF ;                                                                        " &
                " 			ELSIF rec.rec_mode = 'UPDATE' THEN	                                                    " &
                " 				UPDATE 	                                                                            " &
                " 					gls	                                                                            " &
                " 				SET		                                                                            " &
                " 					memo = rec.memo	                                                                " &
                " 				WHERE 	                                                                            " &
                " 					gl_id = rec.gl_id ;	:P_GL_ID := NULL ;                                          " &
                " 			END IF;	                                                                                " &
                "           :P_MODE := rec.rec_mode ;                                                                    " &
                " 		END LOOP; 	                                                                                " &
                "   :P_GL_ID := l_gl_id_str ;                                                                       " &
                " 	:P_MESSAGE := 'SUCCESS' ;	                                                                    " &
                " EXCEPTION	                                                                                        " &
                " 	WHEN OTHERS THEN	                                                                            " &
                " 		:P_MESSAGE := 'ERROR IN INSERTING/UPDATING GL ADJUSTMENTS '|| SQLERRM ;	 :P_GL_ID := NULL ; " &
                " 		ROLLBACK;	                                                                                " &
                " END;	                                                                                            "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_GL_ADJ_XML", OracleDbType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleDbType.Varchar2, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            l_gl_id = New OracleParameter("P_GL_ID", OracleDbType.Clob)
            l_gl_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_gl_id)
            l_mode = New OracleParameter("P_MODE", OracleDbType.Varchar2, 2000)
            l_mode.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_mode)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value <> "SUCCESS" Then
                Return ErrMsg.Value.ToString.Replace("""", "'")
            Else
                '' Added by Jone Selas N on 25-MAR-2020. Checked condition for allowing null value during update and changed tha datatype to CLOB.
                '' Added by Jone Selas N on 30-Jun-2020. Return glIds only during insert, since CLOB couldnt accept NULL during update.
                If l_mode.Value.ToString = "INSERT" Then
                    glIds = DirectCast(l_gl_id.Value, OracleClob).Value.ToString()
                    Return returnVal + "|" + glIds
                Else
                    Return returnVal + "|" + ""
                End If
            End If

        Catch ex As Exception
            returnVal = ex.Message.ToString.Replace("""", "'")
        Finally
            dsGLS.Clear()
            daGLS.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return returnVal
    End Function

    '' Added By Vijay.B for add ExportToExcel button in rgGLAdjustments
    Protected Sub rbHiddenExportExcel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenExportExcel.Click
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim dtExportToExcel As New Data.DataTable
        Dim daExportToExcel As New OracleDataAdapter
        Dim query As String = ""
        Dim l_sortExp As String = " gl_date DESC, gl_id DESC "

        con.ConnectionString = l_OracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If hfWherecond.Value = "" Then
            If hfInsertedGLIDs.Value <> "" Then
                hfWherecond.Value = " AND gl_id IN(" & hfInsertedGLIDs.Value & ") AND gl_type = 'A' "
            Else
                hfWherecond.Value = " AND gl_id = 0 AND gl_type = 'A' "
            End If
        Else
            hfWherecond.Value = hfWherecond.Value & " AND (gl_type = 'A') "
        End If

        If hfSortExpression.Value <> "" Then
            l_sortExp = hfSortExpression.Value
        End If

        Try
            con.Open()
            query = " SELECT                                            " &
                    "   gls.gl_date         gl_date                     " &
                    "   , acc.acc_num       acc_num                     " &
                    "   , acc.name          acc_name                    " &
                    "   , gls.amount_db     amt_db                      " &
                    "   , gls.amount_cr     amt_cr                      " &
                    "   , gls.memo          memo                        " &
                    "   , gls.created_by     created_by                 " &
                    "   , gls.creation_date creation_date               " &
                    " FROM                                              " &
                    "   GLS     gls                                     " &
                    "   JOIN ACCOUNTS acc ON ( gls.acc_id = acc.acc_id )" &
                    " WHERE 1=1 " & hfWherecond.Value.ToUpper &
                    " ORDER BY " & l_sortExp

            cmd = New OracleCommand(query, con)
            daExportToExcel.SelectCommand = cmd
            daExportToExcel.Fill(dtExportToExcel)

            rgExportGrid.DataSource = dtExportToExcel
            rgExportGrid.Rebind()

            rgExportGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
            rgExportGrid.HeaderStyle.Font.Bold = True
            rgExportGrid.MasterTableView.AlternatingItemStyle.BackColor = Drawing.Color.White
            rgExportGrid.Font.Size = 10

            rgExportGrid.MasterTableView.GetColumn("gl_date").HeaderText = "Date"
            TryCast(rgExportGrid.MasterTableView.GetColumn("gl_date"), GridDateTimeColumn).DataFormatString = "{0:MM-dd-yyyy}"
            rgExportGrid.MasterTableView.GetColumn("gl_date").DataType = GetType(DateTime)
            rgExportGrid.MasterTableView.GetColumn("acc_num").HeaderText = "Account"
            rgExportGrid.MasterTableView.GetColumn("acc_num").DataType = GetType(String)
            rgExportGrid.MasterTableView.GetColumn("acc_name").HeaderText = "Account Name"
            rgExportGrid.MasterTableView.GetColumn("acc_name").DataType = GetType(String)
            rgExportGrid.MasterTableView.GetColumn("amt_db").HeaderText = "Debit"
            TryCast(rgExportGrid.MasterTableView.GetColumn("amt_db"), GridNumericColumn).DataFormatString = "{0:C2}"
            rgExportGrid.MasterTableView.GetColumn("amt_db").DataType = GetType(Decimal)
            rgExportGrid.MasterTableView.GetColumn("amt_cr").HeaderText = "Credit"
            TryCast(rgExportGrid.MasterTableView.GetColumn("amt_cr"), GridNumericColumn).DataFormatString = "{0:C2}"
            rgExportGrid.MasterTableView.GetColumn("amt_cr").DataType = GetType(Decimal)
            rgExportGrid.MasterTableView.GetColumn("memo").HeaderText = "Memo"
            rgExportGrid.MasterTableView.GetColumn("memo").DataType = GetType(String)
            rgExportGrid.MasterTableView.GetColumn("created_by").HeaderText = "Entered By"
            rgExportGrid.MasterTableView.GetColumn("created_by").DataType = GetType(String)
            rgExportGrid.MasterTableView.GetColumn("creation_date").HeaderText = "Entered Date"
            TryCast(rgExportGrid.MasterTableView.GetColumn("creation_date"), GridDateTimeColumn).DataFormatString = "{0:MM-dd-yyyy}"

            rgExportGrid.ExportSettings.ExportOnlyData = True
            rgExportGrid.ExportSettings.OpenInNewWindow = True
            rgExportGrid.ExportSettings.FileName = "GLAdjustments_" & Format(DateTime.Now, "MMddyyyyhhmmss")

            If hfExportFormat.Value = "EXCEL" Then
                rgExportGrid.MasterTableView.GetColumn("gl_date").ItemStyle.BorderColor = Drawing.Color.LightGray
                rgExportGrid.MasterTableView.GetColumn("gl_date").HeaderStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.MasterTableView.GetColumn("gl_date").ItemStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.MasterTableView.GetColumn("acc_num").ItemStyle.BorderColor = Drawing.Color.LightGray
                rgExportGrid.MasterTableView.GetColumn("acc_num").HeaderStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.MasterTableView.GetColumn("acc_num").ItemStyle.HorizontalAlign = HorizontalAlign.Left
                rgExportGrid.MasterTableView.GetColumn("acc_name").ItemStyle.BorderColor = Drawing.Color.LightGray
                rgExportGrid.MasterTableView.GetColumn("acc_name").HeaderStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.MasterTableView.GetColumn("acc_name").ItemStyle.HorizontalAlign = HorizontalAlign.Left
                rgExportGrid.MasterTableView.GetColumn("amt_db").ItemStyle.BorderColor = Drawing.Color.LightGray
                rgExportGrid.MasterTableView.GetColumn("amt_db").HeaderStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.MasterTableView.GetColumn("amt_db").ItemStyle.HorizontalAlign = HorizontalAlign.Right
                rgExportGrid.MasterTableView.GetColumn("amt_cr").ItemStyle.BorderColor = Drawing.Color.LightGray
                rgExportGrid.MasterTableView.GetColumn("amt_cr").HeaderStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.MasterTableView.GetColumn("amt_cr").ItemStyle.HorizontalAlign = HorizontalAlign.Right
                rgExportGrid.MasterTableView.GetColumn("memo").ItemStyle.BorderColor = Drawing.Color.LightGray
                rgExportGrid.MasterTableView.GetColumn("memo").HeaderStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.MasterTableView.GetColumn("memo").ItemStyle.HorizontalAlign = HorizontalAlign.Left
                rgExportGrid.MasterTableView.GetColumn("created_by").HeaderStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.MasterTableView.GetColumn("created_by").ItemStyle.HorizontalAlign = HorizontalAlign.Left
                rgExportGrid.MasterTableView.GetColumn("creation_date").HeaderStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.MasterTableView.GetColumn("creation_date").ItemStyle.HorizontalAlign = HorizontalAlign.Center
                rgExportGrid.Rebind()
                rgExportGrid.ExportSettings.Excel.Format = GridExcelExportFormat.Xlsx
                rgExportGrid.MasterTableView.ExportToExcel()
            ElseIf hfExportFormat.Value = "PDF" Then
                rgExportGrid.ExportSettings.Pdf.PageTopMargin = Unit.Pixel(48)
                rgExportGrid.ExportSettings.Pdf.PageLeftMargin = Unit.Pixel(1.5)
                rgExportGrid.ExportSettings.Pdf.PageRightMargin = Unit.Pixel(1)
                rgExportGrid.Rebind()
                rgExportGrid.MasterTableView.ExportToPdf()
            End If
            hfExportFormat.Value = ""
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            dtExportToExcel.Clear()
            daExportToExcel.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    '' Added by Vijay.B 15-Nov-2019 - For Pdf Column Alignment.
    Protected Sub rgExportGrid_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgExportGrid.ItemCreated
        If hfExportFormat.Value = "PDF" Then
            Dim item As GridItem
            item = e.Item
            Select Case item.GetType().Name
                Case "GridHeaderItem"
                    For Each cell As TableCell In item.Cells
                        cell.Style("text-align") = "center"
                    Next
                    Exit Select
                Case "GridDataItem"
                    If TypeOf item Is GridDataItem Then
                        Dim dataItem As GridDataItem = TryCast(item, GridDataItem)
                        For Each col As GridColumn In rgExportGrid.MasterTableView.RenderColumns
                            If col.DataType = GetType(String) Then
                                dataItem(col).Style("text-align") = "left"
                                dataItem(col).Style("margin-left") = Unit.Pixel(6).ToString
                            ElseIf col.DataType = GetType(DateTime) Then
                                dataItem(col).Style("text-align") = "center"
                            ElseIf col.DataType = GetType(Decimal) Then
                                dataItem(col).Style("text-align") = "right"
                                dataItem(col).Style("margin-left") = Unit.Pixel(6).ToString
                            End If
                        Next
                    End If
                    Exit Select
            End Select
        End If
    End Sub
End Class