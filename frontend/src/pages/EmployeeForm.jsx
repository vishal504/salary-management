import { useEffect, useState } from 'react'
import { Button, Card, Form, Input, InputNumber, Select, Space, Typography, message } from 'antd'
import { useNavigate, useParams } from 'react-router-dom'
import { createEmployee, getEmployee, updateEmployee } from '../api/employees.js'

const { Title } = Typography

const CURRENCY_OPTIONS = [
  { value: 'INR', label: 'INR — Indian Rupee' },
  { value: 'USD', label: 'USD — US Dollar' },
  { value: 'EUR', label: 'EUR — Euro' },
  { value: 'GBP', label: 'GBP — British Pound' },
  { value: 'CAD', label: 'CAD — Canadian Dollar' },
  { value: 'AUD', label: 'AUD — Australian Dollar' },
]

export default function EmployeeForm() {
  const { id } = useParams()
  const navigate = useNavigate()
  const isEdit = Boolean(id)
  const [form] = Form.useForm()
  const [loading, setLoading] = useState(false)

  useEffect(() => {
    if (!isEdit) return
    let cancelled = false
    ;(async () => {
      setLoading(true)
      try {
        const employee = await getEmployee(id)
        if (!cancelled) {
          form.setFieldsValue({
            full_name: employee.full_name,
            email: employee.email,
            job_title: employee.job_title,
            department: employee.department,
            country: employee.country,
            salary: employee.salary != null ? Number(employee.salary) : undefined,
            currency: employee.currency,
          })
        }
      } catch {
        if (!cancelled) message.error('Could not load employee')
      } finally {
        if (!cancelled) setLoading(false)
      }
    })()
    return () => {
      cancelled = true
    }
  }, [id, isEdit, form])

  const onFinish = async (values) => {
    setLoading(true)
    try {
      if (isEdit) {
        await updateEmployee(id, values)
        message.success('Employee updated')
      } else {
        await createEmployee(values)
        message.success('Employee created')
      }
      navigate('/employees')
    } catch (err) {
      const msg =
        err.response?.data?.errors?.join?.(', ') ??
        err.response?.data?.error ??
        'Save failed'
      message.error(typeof msg === 'string' ? msg : 'Save failed')
    } finally {
      setLoading(false)
    }
  }

  return (
    <Card style={{ maxWidth: 560 }}>
      <Space direction="vertical" size="large" style={{ width: '100%' }}>
        <Title level={3} style={{ margin: 0 }}>
          {isEdit ? 'Edit employee' : 'New employee'}
        </Title>
        <Form layout="vertical" form={form} onFinish={onFinish}>
          <Form.Item
            name="full_name"
            label="Full name"
            rules={[{ required: true, message: 'Full name is required' }]}
          >
            <Input autoComplete="name" />
          </Form.Item>
          <Form.Item
            name="email"
            label="Email"
            rules={[
              { required: true, message: 'Email is required' },
              { type: 'email', message: 'Email must be valid' },
            ]}
          >
            <Input autoComplete="email" />
          </Form.Item>
          <Form.Item
            name="job_title"
            label="Job title"
            rules={[{ required: true, message: 'Job title is required' }]}
          >
            <Input />
          </Form.Item>
          <Form.Item
            name="department"
            label="Department"
            rules={[{ required: true, message: 'Department is required' }]}
          >
            <Input />
          </Form.Item>
          <Form.Item
            name="country"
            label="Country"
            rules={[{ required: true, message: 'Country is required' }]}
          >
            <Input />
          </Form.Item>
          <Form.Item
            name="salary"
            label="Salary"
            rules={[
              { required: true, message: 'Salary is required' },
              { type: 'number', min: 1, message: 'Salary must be a positive number' },
            ]}
          >
            <InputNumber
              min={1}
              step={1000}
              style={{ width: '100%' }}
              parser={(value) => (value ? value.replace(/[^\d.]/g, '') : '')}
            />
          </Form.Item>
          <Form.Item
            name="currency"
            label="Currency"
            rules={[{ required: true, message: 'Currency is required' }]}
          >
            <Select
              options={CURRENCY_OPTIONS}
              placeholder="Select currency"
              showSearch
              optionFilterProp="label"
            />
          </Form.Item>
          <Form.Item>
            <Space>
              <Button type="primary" htmlType="submit" loading={loading}>
                Save
              </Button>
              <Button onClick={() => navigate('/employees')}>Cancel</Button>
            </Space>
          </Form.Item>
        </Form>
      </Space>
    </Card>
  )
}
