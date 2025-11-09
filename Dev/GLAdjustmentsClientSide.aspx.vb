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
''=========================================================================

Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Collections.Generic

Partial Class Dev_GLAdjustmentsClientSide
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

    <WebMethod(EnableSession:=True)> _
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
            query = " SELECT                                                        " & _
                    "   q.*                                                         " & _
                    " 	, SUM(amt_cr)  OVER () sum_credit	                        " & _
                    " 	, SUM(amt_db) OVER () sum_debit                             " & _
                    "     FROM (                                                    " & _
                    "          SELECT                                               " & _
                    " 	            gls.gl_date		gl_date                         " & _
                    " 	            , acc.acc_num	acc_num                         " & _
                    " 	            , gls.alt_accnt	alt_accnt                       " & _
                    " 	            , gls.amount_db	amt_db                          " & _
                    " 	            , gls.amount_cr	amt_cr                          " & _
                    " 	            , gls.memo		memo                            " & _
                    " 	            , gls.acc_id	acc_id                          " & _
                    " 	            , acc.name		acc_name                        " & _
                    " 	            , gls.gl_id		gl_id                           " & _
                    " 	            , gls.gl_type	gl_type                         " & _
                    "       FROM                                                    " & _
                    " 	        GLS gls	                                            " & _
                    " 	        JOIN ACCOUNTS acc ON (gls.acc_id = acc.acc_id))q    " & _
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

    <WebMethod(EnableSession:=True)> _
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
            query = "SELECT" & _
                            " TRUNC(gl_date)    gl_date" & _
                            ",SUM(amount_db)    db" & _
                            ",SUM(amount_cr)    cr" & _
                            ",count(*)          cnt" & _
                        " FROM" & _
                            " GLS" & _
                        " WHERE" & _
                            " gl_type='A'" & _
                        " GROUP BY" & _
                            " TRUNC(gl_date)" & _
                        " HAVING" & _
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageGLAdjustments(ByVal GlAdjustXml As String) As String
        Dim l_oracleConnStr As New ConnString
        Dim query As String
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetOracleConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim dsGLS As New DataSet
        Dim daGLS As New OracleDataAdapter
        Dim returnVal As String = "SUCCESS"
        Dim ErrMsg, l_gl_id As OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try

            query = "  DECLARE                                                                                      " & _
                "       l_gl_id VARCHAR2(4000) := NULL ;                                                                    " & _
                " BEGIN	                                                                                            " & _
                " 	FOR rec IN (	                                                                                " & _
                " 		SELECT	                                                                                    " & _
                " 			EXTRACTVALUE(VALUE(X),'gl_adj/rec_mode')				                    rec_mode	" & _
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/gl_id')						                gl_id	    " & _
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/gl_date')					                gl_date	    " & _
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/acc_id')					                acc_id	    " & _
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/gl_type')					                gl_type	    " & _
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/alt_account')    			                alt_accnt	" & _
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/amount_db')					                amount_db	" & _
                " 			, EXTRACTVALUE(VALUE(X),'gl_adj/amount_cr')					                amount_cr	" & _
                " 			, backst_pkg.reset_db_string_xml(EXTRACTVALUE(VALUE(X),'gl_adj/memo'))		memo	    " & _
                " 		FROM	                                                                                    " & _
                " 			TABLE(XMLSEQUENCE(XMLTYPE(:P_GL_ADJ_XML).EXTRACT('gl_adjs/gl_adj'))) X	                " & _
                " 		)	                                                                                        " & _
                " 		LOOP	                                                                                    " & _
                " 			IF rec.rec_mode = 'INSERT' THEN	                                                        " & _
                " 				INSERT INTO gls (	                                                                " & _
                " 					gl_date	                                                                        " & _
                " 					, acc_id	                                                                    " & _
                " 					, gl_type	                                                                    " & _
                " 					, alt_accnt	                                                                    " & _
                " 					, amount_db	                                                                    " & _
                " 					, amount_cr	                                                                    " & _
                " 					, memo )	                                                                    " & _
                " 				VALUES (	                                                                        " & _
                " 					rec.gl_date	                                                                    " & _
                " 					, rec.acc_id	                                                                " & _
                " 					, rec.gl_type	                                                                " & _
                " 					, rec.alt_accnt	                                                                " & _
                " 					, rec.amount_db	                                                                " & _
                " 					, rec.amount_cr	                                                                " & _
                " 					, rec.memo	                                                                    " & _
                " 					) 	 RETURNING gl_id INTO :P_GL_ID  ;                                           " & _
                "                   IF  l_gl_id IS NOT NULL THEN                                                    " & _
                "                       l_gl_id := l_gl_id  || ',' || :P_GL_ID ;                                    " & _
                "                    ELSE                                                                           " & _
                "                        l_gl_id := :P_GL_ID ;                                                      " & _
                "                   END IF ;                                                                        " & _
                " 			ELSIF rec.rec_mode = 'UPDATE' THEN	                                                    " & _
                " 				UPDATE 	                                                                            " & _
                " 					gls	                                                                            " & _
                " 				SET		                                                                            " & _
                " 					memo = rec.memo	                                                                " & _
                " 				WHERE 	                                                                            " & _
                " 					gl_id = rec.gl_id ;	:P_GL_ID := NULL ;                                          " & _
                " 			END IF;	                                                                                " & _
                " 		END LOOP; 	                                                                                " & _
                " 	:P_MESSAGE := 'SUCCESS' ;	                                                                    " & _
                "   :P_GL_ID :=l_gl_id;                                                                             " & _
                " EXCEPTION	                                                                                        " & _
                " 	WHEN OTHERS THEN	                                                                            " & _
                " 		:P_MESSAGE := 'ERROR IN INSERTING/UPDATING GL ADJUSTMENTS '|| SQLERRM ;	 :P_GL_ID := NULL ;                   " & _
                " 		ROLLBACK;	                                                                                " & _
                " END;	                                                                                            "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_GL_ADJ_XML", OracleType.Clob).Value = IIf(GlAdjustXml <> "", GlAdjustXml, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            l_gl_id = New OracleParameter("P_GL_ID", OracleType.VarChar, 4000)
            l_gl_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_gl_id)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value <> "SUCCESS" Then
                Return ErrMsg.Value.ToString.Replace("""", "'")
            Else
                Return returnVal + "|" + l_gl_id.Value.ToString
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

End Class