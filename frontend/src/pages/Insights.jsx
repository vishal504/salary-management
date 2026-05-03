import { useEffect, useState } from 'react'
import { Card, Col, Row, Space, Statistic, Table, Typography, message } from 'antd'
import { getInsights } from '../api/employees.js'

const { Title } = Typography

export default function Insights() {
  const [loading, setLoading] = useState(false)
  const [byCountry, setByCountry] = useState([])
  const [byJobTitleCountry, setByJobTitleCountry] = useState([])
  const [topPaying, setTopPaying] = useState([])

  useEffect(() => {
    let cancelled = false
    ;(async () => {
      setLoading(true)
      try {
        const data = await getInsights()
        if (!cancelled) {
          setByCountry(data.by_country ?? [])
          setByJobTitleCountry(data.by_job_title_country ?? [])
          setTopPaying(data.top_paying_job_titles ?? [])
        }
      } catch {
        if (!cancelled) message.error('Could not load insights')
      } finally {
        if (!cancelled) setLoading(false)
      }
    })()
    return () => {
      cancelled = true
    }
  }, [])

  const renderMoney = (value, record) => {
    if (value == null) return '—'
    const amount = Number(value).toLocaleString()
    return record.currency ? `${amount} ${record.currency}` : amount
  }

  const countryColumns = [
    { title: 'Country', dataIndex: 'country', key: 'country' },
    { title: 'Currency', dataIndex: 'currency', key: 'currency' },
    { title: 'Min salary', dataIndex: 'min_salary', key: 'min_salary', render: renderMoney },
    { title: 'Max salary', dataIndex: 'max_salary', key: 'max_salary', render: renderMoney },
    { title: 'Avg salary', dataIndex: 'avg_salary', key: 'avg_salary', render: renderMoney },
    { title: 'Median salary', dataIndex: 'median_salary', key: 'median_salary', render: renderMoney },
    { title: 'Employees', dataIndex: 'employee_count', key: 'employee_count' },
  ]

  const jobColumns = [
    { title: 'Job title', dataIndex: 'job_title', key: 'job_title' },
    { title: 'Country', dataIndex: 'country', key: 'country' },
    { title: 'Currency', dataIndex: 'currency', key: 'currency' },
    { title: 'Avg salary', dataIndex: 'avg_salary', key: 'avg_salary', render: renderMoney },
  ]

  const topPayingColumns = [
    { title: 'Job title', dataIndex: 'job_title', key: 'job_title' },
    { title: 'Currency', dataIndex: 'currency', key: 'currency' },
    { title: 'Avg salary', dataIndex: 'avg_salary', key: 'avg_salary', render: renderMoney },
    { title: 'Employees', dataIndex: 'employee_count', key: 'employee_count' },
  ]

  const totalEmployees = byCountry.reduce((sum, row) => sum + (row.employee_count ?? 0), 0)

  return (
    <Space direction="vertical" size="large" style={{ width: '100%' }}>
      <Title level={3} style={{ margin: 0 }}>
        Salary insights
      </Title>

      <Row gutter={16}>
        <Col xs={24} md={8}>
          <Card loading={loading}>
            <Statistic title="Countries in dataset" value={byCountry.length} />
          </Card>
        </Col>
        <Col xs={24} md={8}>
          <Card loading={loading}>
            <Statistic title="Job title × country rows" value={byJobTitleCountry.length} />
          </Card>
        </Col>
        <Col xs={24} md={8}>
          <Card loading={loading}>
            <Statistic title="Employees counted" value={totalEmployees} />
          </Card>
        </Col>
      </Row>

      <Card title="By country" loading={loading}>
        <Table
          rowKey={(r) => `${r.country}-${r.currency}`}
          pagination={false}
          columns={countryColumns}
          dataSource={byCountry}
        />
      </Card>

      <Card title="By job title and country" loading={loading}>
        <Table
          rowKey={(r) => `${r.job_title}-${r.country}-${r.currency}`}
          pagination={false}
          columns={jobColumns}
          dataSource={byJobTitleCountry}
        />
      </Card>

      <Card title="Top paying job titles" loading={loading}>
        <Table
          rowKey={(r) => `${r.job_title}-${r.currency}`}
          pagination={false}
          columns={topPayingColumns}
          dataSource={topPaying}
        />
      </Card>
    </Space>
  )
}
