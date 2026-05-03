import { useCallback, useEffect, useState } from 'react'
import { Button, Card, Input, Space, Table, Typography, message, Popconfirm } from 'antd'
import { Link } from 'react-router-dom'
import { deleteEmployee, listEmployees } from '../api/employees.js'

const { Title } = Typography

export default function Employees() {
  const [loading, setLoading] = useState(false)
  const [rows, setRows] = useState([])
  const [search, setSearch] = useState('')
  const [searchInput, setSearchInput] = useState('')
  const [pagination, setPagination] = useState({
    current: 1,
    pageSize: 10,
    total: 0,
  })

  const load = useCallback(async (page, pageSize, q) => {
    setLoading(true)
    try {
      const data = await listEmployees({ page, perPage: pageSize, search: q })
      setRows(data.employees ?? [])
      setPagination((prev) => ({
        ...prev,
        current: data.meta?.page ?? page,
        pageSize: data.meta?.per_page ?? pageSize,
        total: data.meta?.total_count ?? 0,
      }))
    } catch (err) {
      message.error(err.response?.data?.error ?? 'Could not load employees')
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => {
    load(pagination.current, pagination.pageSize, search)
  }, [load, pagination.current, pagination.pageSize, search])

  const columns = [
    { title: 'Name', dataIndex: 'full_name', key: 'full_name' },
    { title: 'Email', dataIndex: 'email', key: 'email' },
    { title: 'Job title', dataIndex: 'job_title', key: 'job_title' },
    { title: 'Department', dataIndex: 'department', key: 'department' },
    { title: 'Country', dataIndex: 'country', key: 'country' },
    {
      title: 'Salary',
      key: 'salary',
      render: (_, record) => {
        if (record.salary == null) return '—'
        const amount = Number(record.salary).toLocaleString()
        return record.currency ? `${amount} ${record.currency}` : amount
      },
    },
    { title: 'Currency', dataIndex: 'currency', key: 'currency' },
    {
      title: 'Actions',
      key: 'actions',
      render: (_, record) => (
        <Space>
          <Link to={`/employees/${record.id}/edit`}>Edit</Link>
          <Popconfirm
            title="Delete this employee?"
            okText="Delete"
            cancelText="Cancel"
            okButtonProps={{ danger: true }}
            onConfirm={async () => {
              try {
                await deleteEmployee(record.id)
                message.success('Deleted')
                await load(pagination.current, pagination.pageSize, search)
              } catch (err) {
                message.error('Delete failed')
              }
            }}
          >
            <Button type="link" danger size="small">
              Delete
            </Button>
          </Popconfirm>
        </Space>
      ),
    },
  ]

  return (
    <Card>
      <Space direction="vertical" size="large" style={{ width: '100%' }}>
        <Space wrap style={{ justifyContent: 'space-between', width: '100%' }}>
          <Title level={3} style={{ margin: 0 }}>
            Employees
          </Title>
          <Space wrap>
            <Input.Search
              allowClear
              placeholder="Search name, job title, or country"
              style={{ minWidth: 260 }}
              value={searchInput}
              onChange={(e) => setSearchInput(e.target.value)}
              onSearch={(value) => {
                setSearch(value ?? '')
                setPagination((p) => ({ ...p, current: 1 }))
              }}
            />
            <Link to="/employees/new">
              <Button type="primary">Add employee</Button>
            </Link>
          </Space>
        </Space>

        <Table
          rowKey="id"
          loading={loading}
          columns={columns}
          dataSource={rows}
          pagination={{
            current: pagination.current,
            pageSize: pagination.pageSize,
            total: pagination.total,
            showSizeChanger: true,
            pageSizeOptions: [10, 25, 50, 100],
          }}
          onChange={(pag) => {
            setPagination((prev) => ({
              ...prev,
              current: pag.current ?? 1,
              pageSize: pag.pageSize ?? prev.pageSize,
            }))
          }}
        />
      </Space>
    </Card>
  )
}
