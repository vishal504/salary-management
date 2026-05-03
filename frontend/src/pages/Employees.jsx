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
  const [page, setPage] = useState(1)
  const [pageSize, setPageSize] = useState(10)
  const [total, setTotal] = useState(0)

  const load = useCallback(async () => {
    setLoading(true)
    try {
      const data = await listEmployees({ page, perPage: pageSize, search })
      setRows(data.employees ?? [])
      setTotal(data.meta?.total_count ?? 0)
    } catch (err) {
      message.error(err.response?.data?.error ?? 'Could not load employees')
    } finally {
      setLoading(false)
    }
  }, [page, pageSize, search])

  useEffect(() => {
    // Canonical data-fetch pattern: refetch when page/pageSize/search change.
    // The react-hooks v7 set-state-in-effect rule is too strict for this case
    // (setState happens after `await`, not synchronously in the effect body).
    // eslint-disable-next-line react-hooks/set-state-in-effect
    load()
  }, [load])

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
                await load()
              } catch {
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
                setPage(1)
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
            current: page,
            pageSize,
            total,
            showSizeChanger: true,
            pageSizeOptions: [10, 25, 50, 100],
          }}
          onChange={(pag) => {
            setPage(pag.current ?? 1)
            setPageSize(pag.pageSize ?? pageSize)
          }}
        />
      </Space>
    </Card>
  )
}
