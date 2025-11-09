'=====================================================================================
'' Purpose : To get connection string
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Balkis              04-Nov-2014           Initial
''
''  Nithya.R            17-Aug-2017           Added GenerateWhereClause for filter in all cases
''
'=====================================================================================

Imports Microsoft.VisualBasic
Imports Telerik.Web.UI

Public Class ConnString
    Dim l_connStr As String
    Dim l_oracleConnStr As String

    Public Function GetConnString(ByVal userID As String, ByVal pwd As String, ByVal dataBase As String, ByVal model As String) As String

        If (model = "") Then
            l_connStr = String.Format("Data Source={2};User ID={0};password={1};Unicode=True;Min Pool Size=1;Max Pool Size=2;Pooling=True", userID, pwd, dataBase)
        Else
            l_connStr = String.Format("metadata=res://*/App_Code.{3}.csdl|res://*/App_Code.{3}.ssdl|res://*/App_Code.{3}.msl;provider=Oracle.ManagedDataAccess.Client;provider connection string='DATA SOURCE={2};PASSWORD={1};USER ID={0}'", userID, pwd, dataBase, model)
        End If

        Return l_connStr
    End Function

    Public Function GetOracleConnString(ByVal userID As String, ByVal pwd As String, ByVal dataBase As String) As String
        l_oracleConnStr = String.Format("DATA SOURCE={2};PASSWORD={1};USER ID={0}", userID, pwd, dataBase)
        Return l_oracleConnStr
    End Function

    '' Added by Nithya.R to filter radgrid in all cases
    Public Function GenerateWhereClause(ByVal rgFilterGrid As RadGrid, ByVal l_where As String) As String
        For Each col As GridColumn In rgFilterGrid.MasterTableView.Columns
            If TypeOf col Is GridTemplateColumn Or TypeOf col Is GridBoundColumn Then
                If l_where.IndexOf(col.UniqueName) > 0 And col.DataType.FullName = "System.String" Then
                    l_where = Regex.Replace(l_where, "\bit." & col.UniqueName & "\b", "ToUpper(it." & col.UniqueName & ")")
                End If
            End If
        Next

        Return l_where
    End Function


End Class
